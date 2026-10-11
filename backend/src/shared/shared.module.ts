import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Clock } from './application/ports/clock.js';
import { SecretCipher } from './application/ports/secret-cipher.js';
import type { EnvironmentVariables } from './config/env.validation.js';
import { AesGcmSecretCipher } from './infrastructure/aes-gcm-secret-cipher.js';
import { SystemClock } from './infrastructure/system-clock.js';

/** Cross-feature ports and their adapters, available to every module. */
@Global()
@Module({
  providers: [
    { provide: Clock, useClass: SystemClock },
    {
      provide: SecretCipher,
      useFactory: (config: ConfigService<EnvironmentVariables, true>) =>
        new AesGcmSecretCipher(
          config.get('DEVICE_SECRETS_KEY', { infer: true }),
        ),
      inject: [ConfigService],
    },
  ],
  exports: [Clock, SecretCipher],
})
export class SharedModule {}
