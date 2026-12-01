import { Global, Module } from '@nestjs/common';
import {
  DnsResolver,
  SystemDnsResolver,
  UrlSafetyPolicy,
} from './url-safety-policy.js';

@Global()
@Module({
  providers: [
    UrlSafetyPolicy,
    { provide: DnsResolver, useClass: SystemDnsResolver },
  ],
  exports: [UrlSafetyPolicy, DnsResolver],
})
export class SecurityModule {}
