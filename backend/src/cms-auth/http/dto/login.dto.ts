import { IsEmail, IsString, MaxLength, MinLength } from 'class-validator';

export class LoginDto {
  /**
   * Case-insensitive.
   * @example "admin@bluty.dev"
   */
  @IsEmail()
  @MaxLength(254)
  email: string;

  /** @example "a-long-and-secret-password" */
  @IsString()
  @MinLength(1)
  @MaxLength(128)
  password: string;
}
