import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { FileStorage } from './file-storage.js';
import { LocalFileStorage } from './local-file-storage.js';

@Global()
@Module({
  providers: [
    {
      provide: FileStorage,
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        new LocalFileStorage(config.getOrThrow<string>('STORAGE_DIR')),
    },
  ],
  exports: [FileStorage],
})
export class StorageModule {}
