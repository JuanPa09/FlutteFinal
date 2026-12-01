import { lookup as dnsLookup, LookupAddress, LookupOptions } from 'node:dns';
import { isIP } from 'node:net';
import { Inject, Injectable, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Agent, errors as undiciErrors, request } from 'undici';
import { isPublicIp } from '../../core/security/ip-ranges.js';
import {
  InvalidUrlError,
  normalizeUrl,
} from '../../core/security/url-normalizer.js';
import { UrlSafetyPolicy } from '../../core/security/url-safety-policy.js';
import { ExtractionError } from './extraction.types.js';

export interface FetchedResource {
  finalUrl: string;
  contentType: string;
  charset: string | null;
  body: Uint8Array;
}

/** Qué destinos se permiten. Por defecto, la política del ADR-0005; los tests inyectan otra. */
export interface FetchPolicy {
  /** Chequeo de la URL antes de cada salto (esquema, credenciales, nombres locales, IP literales). */
  isUrlAllowed(url: string): Promise<boolean>;
  /** Chequeo de CADA IP resuelta, en el momento de conectar (cubre el DNS rebinding). */
  isAddressAllowed(address: string): boolean;
}

export const FETCH_POLICY = Symbol('FETCH_POLICY');

class BlockedAddressError extends Error {
  readonly code = 'EBLOCKEDADDRESS';
}

const MAX_REDIRECTS = 5;
const USER_AGENT = 'DocAgentsBot/1.0 (lector de documentación)';

/**
 * Cliente HTTP para descargar páginas registradas por los admins (spec 003, CA-5/CA-6, ADR-0005).
 *
 * - Valida la URL en cada salto de redirección (máximo 5).
 * - Valida cada IP resuelta al conectar, con un `lookup` propio en el Agent de undici.
 * - Corta por tiempo total y por tamaño máximo del cuerpo.
 */
@Injectable()
export class SafeHttpClient {
  private readonly timeoutMs: number;
  private readonly maxBytes: number;
  private readonly policy: FetchPolicy;
  private readonly agent: Agent;

  constructor(
    config: ConfigService,
    urlPolicy: UrlSafetyPolicy,
    @Optional() @Inject(FETCH_POLICY) policy?: FetchPolicy | null,
  ) {
    this.timeoutMs = config.get<number>('FETCH_TIMEOUT_MS') ?? 15_000;
    this.maxBytes = config.get<number>('FETCH_MAX_BYTES') ?? 5 * 1024 * 1024;
    this.policy = policy ?? {
      isUrlAllowed: async (url) => (await urlPolicy.check(url)).allowed,
      isAddressAllowed: isPublicIp,
    };
    const isAddressAllowed = (ip: string) => this.policy.isAddressAllowed(ip);
    this.agent = new Agent({
      connect: {
        timeout: this.timeoutMs,
        lookup: (
          hostname: string,
          options: LookupOptions,
          callback: LookupCallback,
        ) => {
          dnsLookup(hostname, { ...options, all: true }, (error, addresses) => {
            if (error) return callback(error, '', 0);
            const list = addresses as LookupAddress[];
            const blocked = list.find((a) => !isAddressAllowed(a.address));
            if (blocked) {
              return callback(
                new BlockedAddressError(`IP no permitida: ${blocked.address}`),
                '',
                0,
              );
            }
            if (options.all) return callback(null, list);
            return callback(null, list[0].address, list[0].family);
          });
        },
      },
    });
  }

  async fetch(rawUrl: string): Promise<FetchedResource> {
    let url = this.normalize(rawUrl);
    const signal = AbortSignal.timeout(this.timeoutMs);

    for (let hop = 0; hop <= MAX_REDIRECTS; hop++) {
      await this.assertAllowed(url);
      let response: Awaited<ReturnType<typeof request>>;
      try {
        response = await request(url, {
          dispatcher: this.agent,
          method: 'GET',
          signal,
          headers: {
            'user-agent': USER_AGENT,
            accept:
              'text/html,application/xhtml+xml,text/plain,text/markdown,application/pdf;q=0.9,*/*;q=0.5',
          },
        });
      } catch (error) {
        throw this.mapError(error);
      }

      const { statusCode, headers, body } = response;
      if (statusCode >= 300 && statusCode < 400 && headers.location) {
        await body.dump();
        const location = Array.isArray(headers.location)
          ? headers.location[0]
          : headers.location;
        url = this.normalize(new URL(location, url).href);
        continue;
      }
      if (statusCode === 404 || statusCode === 410) {
        await body.dump();
        throw new ExtractionError('NOT_FOUND', `HTTP ${statusCode}`);
      }
      if (statusCode >= 400) {
        await body.dump();
        throw new ExtractionError('FETCH_FAILED', `HTTP ${statusCode}`);
      }

      const rawType = String(headers['content-type'] ?? '');
      const [mime, ...params] = rawType.split(';').map((p) => p.trim());
      const charset =
        params
          .find((p) => p.toLowerCase().startsWith('charset='))
          ?.slice(8)
          .replace(/"/g, '') ?? null;
      return {
        finalUrl: url,
        contentType: mime.toLowerCase(),
        charset: charset?.toLowerCase() ?? null,
        body: await this.readBody(body),
      };
    }
    throw new ExtractionError('FETCH_FAILED', 'Demasiadas redirecciones');
  }

  private normalize(url: string): string {
    try {
      return normalizeUrl(url);
    } catch (error) {
      if (error instanceof InvalidUrlError)
        throw new ExtractionError('URL_NOT_ALLOWED', error.message);
      throw error;
    }
  }

  private async assertAllowed(url: string): Promise<void> {
    const host = new URL(url).hostname.replace(/^\[|\]$/g, '');
    const literalBlocked =
      isIP(host) !== 0 && !this.policy.isAddressAllowed(host);
    if (literalBlocked || !(await this.policy.isUrlAllowed(url))) {
      throw new ExtractionError('URL_NOT_ALLOWED', url);
    }
  }

  private async readBody(
    body: AsyncIterable<Uint8Array> & { destroy(): void },
  ): Promise<Uint8Array> {
    const chunks: Uint8Array[] = [];
    let size = 0;
    try {
      for await (const chunk of body) {
        size += chunk.length;
        if (size > this.maxBytes) {
          body.destroy();
          throw new ExtractionError(
            'FETCH_FAILED',
            'La página supera el tamaño máximo',
          );
        }
        chunks.push(chunk);
      }
    } catch (error) {
      throw this.mapError(error);
    }
    return Buffer.concat(chunks);
  }

  private mapError(error: unknown): ExtractionError {
    if (error instanceof ExtractionError) return error;
    const cause = (error as { cause?: unknown }).cause;
    if (
      error instanceof BlockedAddressError ||
      cause instanceof BlockedAddressError
    ) {
      return new ExtractionError('URL_NOT_ALLOWED', (error as Error).message);
    }
    if (error instanceof undiciErrors.UndiciError || error instanceof Error) {
      return new ExtractionError('FETCH_FAILED', (error as Error).message);
    }
    return new ExtractionError('FETCH_FAILED', String(error));
  }
}

type LookupCallback = (
  error: NodeJS.ErrnoException | null,
  address: string | LookupAddress[],
  family?: number,
) => void;
