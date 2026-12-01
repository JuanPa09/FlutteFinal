import sharp from 'sharp';
import {
  AVATAR_SIZE,
  AvatarError,
  AvatarProcessor,
  sniffImageFormat,
} from './avatar.processor.js';

const RED = { r: 220, g: 20, b: 20 };
const BLUE = { r: 20, g: 20, b: 220 };

/** Imagen de color sólido en el formato pedido. */
const solid = (
  format: 'jpeg' | 'png' | 'webp',
  width = 64,
  height = 64,
  color = RED,
) =>
  sharp({ create: { width, height, channels: 3, background: color } })
    .toFormat(format)
    .toBuffer();

/** Mitad izquierda roja, mitad derecha azul. */
const halves = async (width: number, height: number) => {
  const right = await sharp({
    create: { width: width / 2, height, channels: 3, background: BLUE },
  })
    .png()
    .toBuffer();
  return sharp({ create: { width, height, channels: 3, background: RED } })
    .composite([{ input: right, left: width / 2, top: 0 }])
    .png()
    .toBuffer();
};

const pixel = async (image: Buffer, x: number, y: number) => {
  const { data, info } = await sharp(image)
    .raw()
    .toBuffer({ resolveWithObject: true });
  const i = (y * info.width + x) * info.channels;
  return { r: data[i], g: data[i + 1], b: data[i + 2] };
};
const isRed = (p: { r: number; b: number }) => p.r > 150 && p.b < 100;
const isBlue = (p: { r: number; b: number }) => p.b > 150 && p.r < 100;

const failsWith = async (promise: Promise<unknown>, code: string) => {
  await expect(promise).rejects.toBeInstanceOf(AvatarError);
  await expect(promise).rejects.toMatchObject({ code });
};

describe('sniffImageFormat (CA-9: por contenido)', () => {
  it.each(['jpeg', 'png', 'webp'] as const)('reconoce %s', async (format) => {
    expect(sniffImageFormat(await solid(format))).toBe(format);
  });

  it.each([
    ['PDF', Buffer.from('%PDF-1.7\n...')],
    ['GIF', Buffer.from('GIF89a......')],
    ['SVG', Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"/>')],
    ['RIFF que no es WebP (WAV)', Buffer.from('RIFF\0\0\0\0WAVEfmt ')],
    ['vacío', Buffer.alloc(0)],
    ['muy corto', Buffer.from([0xff, 0xd8])],
  ])('rechaza %s', (_, bytes) => {
    expect(sniffImageFormat(bytes)).toBeNull();
  });
});

describe('AvatarProcessor (ADR-0007)', () => {
  const processor = new AvatarProcessor();

  it.each(['jpeg', 'png', 'webp'] as const)(
    'CA-8: %s → WebP de 512×512',
    async (format) => {
      const { webp } = await processor.process(await solid(format, 1200, 800));
      const meta = await sharp(webp).metadata();
      expect(meta.format).toBe('webp');
      expect([meta.width, meta.height]).toEqual([AVATAR_SIZE, AVATAR_SIZE]);
    },
  );

  it('una imagen pequeña también queda en 512×512', async () => {
    const { webp } = await processor.process(await solid('png', 40, 40));
    const meta = await sharp(webp).metadata();
    expect([meta.width, meta.height]).toEqual([AVATAR_SIZE, AVATAR_SIZE]);
  });

  it('quita los metadatos, incluida la ubicación GPS', async () => {
    const withGps = await sharp(await solid('jpeg'))
      .withExif({
        IFD0: { Make: 'TelefonoX', Model: 'Modelo 9' },
        IFD3: { GPSLatitudeRef: 'N', GPSLatitude: '14/1 38/1 0/1' },
      })
      .jpeg()
      .toBuffer();
    expect((await sharp(withGps).metadata()).exif).toBeDefined();

    const { webp } = await processor.process(withGps);
    const meta = await sharp(webp).metadata();
    expect(meta.exif).toBeUndefined();
    expect(meta.xmp).toBeUndefined();
    expect(meta.icc).toBeUndefined();
    expect(webp.includes(Buffer.from('TelefonoX'))).toBe(false);
  });

  it('aplica la orientación EXIF antes de recortar (foto girada del teléfono)', async () => {
    // 200×100: izquierda roja, derecha azul. Orientación 6 = girar 90° a la derecha:
    // la mitad roja queda arriba y la azul abajo.
    const rotated = await sharp(await halves(200, 100))
      .withMetadata({ orientation: 6 })
      .jpeg()
      .toBuffer();

    const { webp } = await processor.process(rotated);
    expect(isRed(await pixel(webp, 128, 100))).toBe(true);
    expect(isBlue(await pixel(webp, 128, 412))).toBe(true);
  });

  it('la versión depende del contenido', async () => {
    const red = await processor.process(await solid('png'));
    const again = await processor.process(await solid('png'));
    const blue = await processor.process(await solid('png', 64, 64, BLUE));
    expect(red.version).toMatch(/^[0-9a-f]{16}$/);
    expect(again.version).toBe(red.version);
    expect(blue.version).not.toBe(red.version);
  });

  it('CA-9: un PDF renombrado → UNSUPPORTED_IMAGE_TYPE', async () => {
    await failsWith(
      processor.process(Buffer.from('%PDF-1.7 contenido')),
      'UNSUPPORTED_IMAGE_TYPE',
    );
  });

  it('una firma JPEG seguida de basura → IMAGE_UNREADABLE', async () => {
    const fake = Buffer.concat([
      Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
      Buffer.alloc(2000, 7),
    ]);
    await failsWith(processor.process(fake), 'IMAGE_UNREADABLE');
  });

  it('un JPEG truncado → IMAGE_UNREADABLE', async () => {
    const jpeg = await sharp(await halves(400, 400))
      .jpeg()
      .toBuffer();
    await failsWith(
      processor.process(jpeg.subarray(0, Math.floor(jpeg.length / 2))),
      'IMAGE_UNREADABLE',
    );
  });

  it('una imagen con más píxeles que el límite → IMAGE_UNREADABLE sin decodificarla', async () => {
    const small = new AvatarProcessor(100 * 100);
    await failsWith(
      small.process(await solid('png', 101, 100)),
      'IMAGE_UNREADABLE',
    );
    await expect(
      small.process(await solid('png', 100, 100)),
    ).resolves.toBeDefined();
  });
});
