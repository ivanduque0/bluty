import 'reflect-metadata';
import { plainToInstance, Transform, Type } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  Min,
  MinLength,
  ValidateIf,
  validateSync,
} from 'class-validator';

/** Environment variables the API needs. Validated at startup: the app fails fast if one is missing or invalid. */
export class EnvironmentVariables {
  /** API docs (/docs, /openapi.json) are only served outside production. */
  @IsIn(['development', 'test', 'production'])
  NODE_ENV: 'development' | 'test' | 'production' = 'development';

  /** Overrides the default above, e.g. to show the docs in a local production-like stack. */
  @IsOptional()
  @Transform(({ value }: { value: unknown }) =>
    value === 'true' ? true : value === 'false' ? false : value,
  )
  @IsBoolean()
  API_DOCS_ENABLED?: boolean;

  @IsString()
  @IsNotEmpty()
  DATABASE_URL: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  PORT = 3000;

  /** HMAC secret for CMS access tokens. Different from the app's secret. */
  @IsString()
  @MinLength(32)
  CMS_JWT_SECRET: string;

  @Type(() => Number)
  @IsInt()
  @Min(60)
  CMS_ACCESS_TOKEN_TTL_SECONDS = 900;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  CMS_REFRESH_TOKEN_TTL_DAYS = 30;

  /** HMAC secret for app access tokens. Must differ from CMS_JWT_SECRET. */
  @IsString()
  @MinLength(32)
  APP_JWT_SECRET: string;

  @Type(() => Number)
  @IsInt()
  @Min(60)
  APP_ACCESS_TOKEN_TTL_SECONDS = 900;

  /** Each refresh starts a new window, so only users inactive for this long must log in again. */
  @Type(() => Number)
  @IsInt()
  @Min(1)
  APP_REFRESH_TOKEN_TTL_DAYS = 90;

  /**
   * AES-256 key that encrypts device secrets and controller–actuator keys at rest: 32 random
   * bytes as base64url. Changing it makes the stored secrets unreadable.
   */
  @Matches(/^[A-Za-z0-9_-]{43}$/, {
    message:
      'DEVICE_SECRETS_KEY must be 32 random bytes encoded as base64url (43 characters)',
  })
  DEVICE_SECRETS_KEY: string;

  /**
   * Shared with the CMS server: a request carrying it may say which browser IP it comes
   * from (X-Client-IP), so rate limits count per person instead of per CMS server. Unset:
   * that header is never trusted and every limit uses the connection's IP.
   */
  @IsOptional()
  @IsString()
  @MinLength(32)
  CMS_PROXY_SECRET?: string;

  /**
   * MQTT broker for the online controllers (ADR-0002), e.g. mqtts://localhost:8883. TLS
   * only. Unset or empty: the API runs without the device link (BLE opening keeps working).
   */
  @Transform(({ value }: { value: unknown }) =>
    value === '' ? undefined : value,
  )
  @IsOptional()
  @Matches(/^mqtts:\/\/\S+$/, {
    message: 'MQTT_URL must be an mqtts:// URL (the broker only accepts TLS)',
  })
  MQTT_URL?: string;

  /** The local CA and the backend's client certificate (docker/mosquitto/certs.sh). */
  @ValidateIf((env: EnvironmentVariables) => env.MQTT_URL !== undefined)
  @IsString()
  @IsNotEmpty()
  MQTT_CA_FILE?: string;

  @ValidateIf((env: EnvironmentVariables) => env.MQTT_URL !== undefined)
  @IsString()
  @IsNotEmpty()
  MQTT_CERT_FILE?: string;

  @ValidateIf((env: EnvironmentVariables) => env.MQTT_URL !== undefined)
  @IsString()
  @IsNotEmpty()
  MQTT_KEY_FILE?: string;

  /** Fixed, so the broker keeps the API's session (and its queued events) across restarts. */
  @IsString()
  @Matches(/^[A-Za-z0-9-]{1,64}$/)
  MQTT_CLIENT_ID = 'bluty-backend';

  /**
   * Redis, e.g. redis://localhost:6379: hands a controller's reply to a remote opening to the
   * API instance waiting for it. Unset or empty: replies stay in memory, which only works
   * with a single API instance.
   */
  @Transform(({ value }: { value: unknown }) =>
    value === '' ? undefined : value,
  )
  @IsOptional()
  @Matches(/^rediss?:\/\/\S+$/, {
    message: 'REDIS_URL must be a redis:// or rediss:// URL',
  })
  REDIS_URL?: string;
}

export function validateEnv(
  config: Record<string, unknown>,
): EnvironmentVariables {
  const env = plainToInstance(EnvironmentVariables, config);
  const details = validateSync(env).map((error) =>
    Object.values(error.constraints ?? {}).join(', '),
  );
  // With one secret for both, a CMS token would also be a valid app token, and the other way round.
  if (env.APP_JWT_SECRET && env.APP_JWT_SECRET === env.CMS_JWT_SECRET) {
    details.push('APP_JWT_SECRET must differ from CMS_JWT_SECRET');
  }

  if (details.length > 0) {
    throw new Error(
      `Invalid environment variables:\n  - ${details.join('\n  - ')}`,
    );
  }
  return env;
}
