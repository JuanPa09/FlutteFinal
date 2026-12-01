import { lookup } from 'node:dns/promises';
import { isIP } from 'node:net';
import { Injectable } from '@nestjs/common';
import { isPublicIp } from './ip-ranges.js';

export type UrlRejection =
  | 'SCHEME'
  | 'CREDENTIALS'
  | 'LOCAL_HOST'
  | 'PRIVATE_IP'
  | 'RESOLVES_TO_PRIVATE_IP';

export type UrlCheck =
  { allowed: true } | { allowed: false; reason: UrlRejection };

/** Resolución DNS inyectable para poder probar sin red. */
export abstract class DnsResolver {
  /** Todas las IP del host; `[]` si no resuelve. */
  abstract resolveAll(hostname: string): Promise<string[]>;
}

export class SystemDnsResolver extends DnsResolver {
  async resolveAll(hostname: string): Promise<string[]> {
    try {
      const results = await lookup(hostname, { all: true, verbatim: true });
      return results.map((r) => r.address);
    } catch {
      return [];
    }
  }
}

const LOCAL_SUFFIXES = [
  '.localhost',
  '.local',
  '.internal',
  '.lan',
  '.home.arpa',
];

/**
 * Política anti-SSRF del ADR-0005. Se usa al registrar URLs (spec 002) y debe
 * volver a usarse justo antes de descargarlas (spec 003) por el DNS rebinding.
 */
@Injectable()
export class UrlSafetyPolicy {
  constructor(private readonly dns: DnsResolver) {}

  async check(rawUrl: string): Promise<UrlCheck> {
    let url: URL;
    try {
      url = new URL(rawUrl);
    } catch {
      return { allowed: false, reason: 'SCHEME' };
    }
    if (url.protocol !== 'http:' && url.protocol !== 'https:') {
      return { allowed: false, reason: 'SCHEME' };
    }
    if (url.username || url.password) {
      return { allowed: false, reason: 'CREDENTIALS' };
    }

    const host = url.hostname
      .toLowerCase()
      .replace(/^\[|\]$/g, '')
      .replace(/\.$/, '');

    if (isIP(host)) {
      return isPublicIp(host)
        ? { allowed: true }
        : { allowed: false, reason: 'PRIVATE_IP' };
    }

    // Nombres locales o de una sola palabra (p. ej. "intranet") son de red interna.
    if (
      host === 'localhost' ||
      LOCAL_SUFFIXES.some((suffix) => host.endsWith(suffix)) ||
      !host.includes('.')
    ) {
      return { allowed: false, reason: 'LOCAL_HOST' };
    }

    // Si no resuelve, se acepta: la spec 003 reportará si la página no se puede leer.
    const addresses = await this.dns.resolveAll(host);
    if (addresses.some((address) => !isPublicIp(address))) {
      return { allowed: false, reason: 'RESOLVES_TO_PRIVATE_IP' };
    }
    return { allowed: true };
  }
}
