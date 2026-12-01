import { isPublicIp } from './ip-ranges.js';
import { DnsResolver, UrlSafetyPolicy } from './url-safety-policy.js';

class FakeDns extends DnsResolver {
  constructor(private readonly records: Record<string, string[]> = {}) {
    super();
  }
  resolveAll(hostname: string): Promise<string[]> {
    return Promise.resolve(this.records[hostname] ?? []);
  }
}

describe('isPublicIp', () => {
  it.each(['8.8.8.8', '1.1.1.1', '2606:4700:4700::1111', '::ffff:8.8.8.8'])(
    '%s es pública',
    (ip) => expect(isPublicIp(ip)).toBe(true),
  );

  it.each([
    '127.0.0.1',
    '10.1.2.3',
    '172.16.0.1',
    '172.31.255.255',
    '192.168.1.10',
    '169.254.169.254', // metadatos de la nube
    '100.64.0.1',
    '0.0.0.0',
    '224.0.0.1',
    '255.255.255.255',
    '::1',
    '::',
    'fc00::1',
    'fd12:3456::1',
    'fe80::1',
    '::ffff:127.0.0.1',
    '::ffff:7f00:1', // 127.0.0.1 en hexadecimal
    '64:ff9b::10.0.0.1',
    '[::1]',
    'no-es-ip',
  ])('%s NO es pública', (ip) => expect(isPublicIp(ip)).toBe(false));
});

describe('UrlSafetyPolicy (CA-17, ADR-0005)', () => {
  const policy = (records?: Record<string, string[]>) =>
    new UrlSafetyPolicy(new FakeDns(records));

  it('acepta un dominio público que resuelve a IP pública', async () => {
    const result = await policy({
      'docs.ejemplo.com': ['93.184.216.34'],
    }).check('https://docs.ejemplo.com/guia');
    expect(result).toEqual({ allowed: true });
  });

  it('acepta un dominio que no resuelve (lo reporta la spec 003)', async () => {
    await expect(
      policy().check('https://no-existe.ejemplo.com'),
    ).resolves.toEqual({
      allowed: true,
    });
  });

  it.each([
    ['http://localhost:3000', 'LOCAL_HOST'],
    ['http://LOCALHOST', 'LOCAL_HOST'],
    ['http://app.localhost', 'LOCAL_HOST'],
    ['http://impresora.local', 'LOCAL_HOST'],
    ['http://api.internal', 'LOCAL_HOST'],
    ['http://intranet/wiki', 'LOCAL_HOST'],
    ['http://127.0.0.1:5432', 'PRIVATE_IP'],
    ['http://192.168.0.1/admin', 'PRIVATE_IP'],
    ['http://10.0.0.5', 'PRIVATE_IP'],
    ['http://169.254.169.254/latest/meta-data', 'PRIVATE_IP'],
    ['http://[::1]/', 'PRIVATE_IP'],
    ['http://[::ffff:127.0.0.1]/', 'PRIVATE_IP'],
    ['http://2130706433/', 'PRIVATE_IP'], // 127.0.0.1 en decimal
    ['http://0x7f.1/', 'PRIVATE_IP'], // 127.0.0.1 en hexadecimal
    ['https://usuario:clave@ejemplo.com', 'CREDENTIALS'],
    ['ftp://ejemplo.com', 'SCHEME'],
  ])('rechaza %s (%s)', async (url, reason) => {
    await expect(policy().check(url)).resolves.toEqual({
      allowed: false,
      reason,
    });
  });

  it('rechaza un dominio público que resuelve a una IP privada', async () => {
    const result = await policy({
      'trampa.ejemplo.com': ['93.184.216.34', '10.0.0.1'],
    }).check('https://trampa.ejemplo.com');
    expect(result).toEqual({
      allowed: false,
      reason: 'RESOLVES_TO_PRIVATE_IP',
    });
  });
});
