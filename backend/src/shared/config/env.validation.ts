import 'reflect-metadata';
import { plainToInstance, Type } from 'class-transformer';
import {
  IsInt,
  IsNotEmpty,
  IsString,
  Min,
  MinLength,
  validateSync,
} from 'class-validator';

/** Environment variables the API needs. Validated at startup: the app fails fast if one is missing or invalid. */
export class EnvironmentVariables {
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
}

export function validateEnv(
  config: Record<string, unknown>,
): EnvironmentVariables {
  const env = plainToInstance(EnvironmentVariables, config);
  const errors = validateSync(env);

  if (errors.length > 0) {
    const details = errors
      .map((error) => Object.values(error.constraints ?? {}).join(', '))
      .join('\n  - ');
    throw new Error(`Invalid environment variables:\n  - ${details}`);
  }
  return env;
}
