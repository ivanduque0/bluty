import { Transform } from 'class-transformer';
import { IsEmail, IsIn, IsString, MaxLength, MinLength } from 'class-validator';
import { CMS_ROLES, type CmsRole } from '../../../cms-auth/domain/cms-role.js';

export class CreateCmsUserDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim().toLowerCase() : value,
  )
  @IsEmail()
  @MaxLength(254)
  email: string;

  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  fullName: string;

  @IsIn(CMS_ROLES)
  role: CmsRole;

  /** Initial password, set by the super admin. 12+ characters (OWASP). */
  @IsString()
  @MinLength(12)
  @MaxLength(128)
  password: string;
}
