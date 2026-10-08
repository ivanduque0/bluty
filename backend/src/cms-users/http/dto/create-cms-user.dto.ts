import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsIn, IsString, MaxLength, MinLength } from 'class-validator';
import { CMS_ROLES, type CmsRole } from '../../../cms-auth/domain/cms-role.js';

export class CreateCmsUserDto {
  /**
   * Stored in lower case. Must not belong to any CMS user, including deleted ones.
   * @example "staff@bluty.dev"
   */
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim().toLowerCase() : value,
  )
  @IsEmail()
  @MaxLength(254)
  email: string;

  /** @example "Luis Pérez" */
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  fullName: string;

  @ApiProperty({ enum: CMS_ROLES, example: 'staff' })
  @IsIn(CMS_ROLES)
  role: CmsRole;

  /**
   * Initial password, set by the super admin. 12+ characters (OWASP).
   * @example "a-strong-initial-password"
   */
  @IsString()
  @MinLength(12)
  @MaxLength(128)
  password: string;
}
