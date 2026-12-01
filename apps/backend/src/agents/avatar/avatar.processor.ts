import { createHash } from 'node:crypto';
import sharp from 'sharp';

/** ADR-0007: toda imagen se re-codifica; nunca se guarda ni se sirve el original. */
export const AVATAR_SIZE = 512;
/** Más que una foto de 40 MP no hace falta para un ícono, y acota la memoria al decodificar. */
export const MAX_AVATAR_PIXELS = 40_000_000;

export type AvatarErrorCode = 'UNSUPPORTED_IMAGE_TYPE' | 'IMAGE_UNREADABLE';

export class AvatarError extends Error {
  constructor(readonly code: AvatarErrorCode) {
    super(code);
  }
}

export interface ProcessedAvatar {
  webp: Buffer;
  /** 16 hex del sha256: ETag y clave de caché (plan 004 §3). */
  version: string;
}

type ImageFormat = 'jpeg' | 'png' | 'webp';

const startsWith = (bytes: Uint8Array, signature: number[], offset = 0) =>
  bytes.length >= offset + signature.length &&
  signature.every((byte, i) => bytes[offset + i] === byte);

/** CA-9: el formato se decide por la firma del archivo, no por la extensión ni el tipo declarado. */
export function sniffImageFormat(bytes: Uint8Array): ImageFormat | null {
  if (startsWith(bytes, [0xff, 0xd8, 0xff])) return 'jpeg';
  if (startsWith(bytes, [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) {
    return 'png';
  }
  if (
    startsWith(bytes, [0x52, 0x49, 0x46, 0x46]) && // "RIFF"
    startsWith(bytes, [0x57, 0x45, 0x42, 0x50], 8) // "WEBP"
  ) {
    return 'webp';
  }
  return null;
}

/** Sin @Injectable: se registra con useFactory (el límite de píxeles se baja en los tests). */
export class AvatarProcessor {
  constructor(private readonly maxPixels: number = MAX_AVATAR_PIXELS) {}

  /**
   * JPG, PNG o WebP → WebP de 512×512, recortado al centro, con la orientación EXIF aplicada
   * y sin metadatos (sharp no copia EXIF, GPS ni ICC si no se le pide).
   */
  async process(bytes: Uint8Array): Promise<ProcessedAvatar> {
    const format = sniffImageFormat(bytes);
    if (!format) throw new AvatarError('UNSUPPORTED_IMAGE_TYPE');

    let webp: Buffer;
    try {
      webp = await sharp(bytes, {
        limitInputPixels: this.maxPixels,
        // Un archivo truncado o dañado falla en lugar de decodificarse a medias.
        failOn: 'warning',
      })
        .rotate()
        .resize(AVATAR_SIZE, AVATAR_SIZE, { fit: 'cover' })
        .webp({ quality: 85 })
        .toBuffer();
    } catch {
      throw new AvatarError('IMAGE_UNREADABLE');
    }
    const version = createHash('sha256')
      .update(webp)
      .digest('hex')
      .slice(0, 16);
    return { webp, version };
  }
}
