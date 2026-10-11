import { IsString, MaxLength, MinLength } from 'class-validator';

export class ChangeOwnPasswordDto {
  /** Confirms it's really you, even with a session open. */
  @IsString()
  @MinLength(1)
  @MaxLength(128)
  currentPassword: string;

  /**
   * 12+ characters (OWASP), different from the current one.
   * @example "a-new-strong-password"
   */
  @IsString()
  @MinLength(12)
  @MaxLength(128)
  newPassword: string;
}

export class ResetCmsUserPasswordDto {
  /**
   * 12+ characters (OWASP). The super admin hands it to the user.
   * @example "a-new-strong-password"
   */
  @IsString()
  @MinLength(12)
  @MaxLength(128)
  newPassword: string;
}
