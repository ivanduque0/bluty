import { IsString, MaxLength } from 'class-validator';

export class RefreshTokenDto {
  /**
   * Refresh token from the last login or refresh. Single use.
   * @example "3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM"
   */
  @IsString()
  @MaxLength(100)
  refreshToken: string;
}
