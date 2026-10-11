import { Transform } from 'class-transformer';
import {
  IsIn,
  IsOptional,
  IsString,
  MaxLength,
  MinLength,
} from 'class-validator';
import {
  DEVICE_PLATFORMS,
  type DevicePlatform,
} from '../../domain/user-device.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** Sent automatically by the app; see ADR-0007 for how each platform obtains it. */
class DeviceIdentifierField {
  /**
   * `ANDROID_ID` on Android; an app-generated UUID stored in the Keychain on iOS.
   * @example "9774d56d682e549c"
   */
  @IsString()
  @MinLength(8)
  @MaxLength(128)
  deviceIdentifier: string;
}

export class AppLoginDto extends DeviceIdentifierField {
  /**
   * Numbers without a country code are read as Venezuelan.
   * @example "0412-123-4567"
   */
  @IsString()
  @MaxLength(30)
  phone: string;

  /**
   * Shown in the CMS so staff can recognise the phone.
   * @example "iPhone 15 de María"
   */
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MaxLength(100)
  deviceName?: string | null;

  @IsIn(DEVICE_PLATFORMS)
  platform: DevicePlatform;
}

export class AppRefreshDto extends DeviceIdentifierField {
  /**
   * Refresh token from the last login or refresh. Single use.
   * @example "3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM"
   */
  @IsString()
  @MaxLength(100)
  refreshToken: string;
}

export class AppLogoutDto {
  /** @example "3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM" */
  @IsString()
  @MaxLength(100)
  refreshToken: string;
}

/** A new app session: a short-lived access token and a single-use refresh token. */
export class AppSessionTokensDto {
  /** JWT to send as `Authorization: Bearer <token>`. */
  accessToken: string;

  /**
   * Seconds until the access token expires.
   * @example 900
   */
  expiresIn: number;

  /**
   * Opaque "<id>.<secret>" token for POST /app/auth/refresh. Rotated on every use, which
   * also extends the session: reusing an old one ends every session of the device.
   * @example "3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM"
   */
  refreshToken: string;
}
