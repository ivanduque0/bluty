import { ApiProperty } from '@nestjs/swagger';
import { CMS_ROLES, type CmsRole } from '../../../cms-auth/domain/cms-role.js';
import type { CmsUser } from '../../domain/cms-user.js';

/** Public shape of a CMS user. Never includes the password hash. */
export class CmsUserResponseDto {
  /** @example "8d0f5c1e-3b2a-4f6d-9c7e-1a2b3c4d5e6f" */
  id: string;

  /** @example "staff@bluty.dev" */
  email: string;

  /** @example "Luis Pérez" */
  fullName: string;

  @ApiProperty({ enum: CMS_ROLES, example: 'staff' })
  role: CmsRole;

  createdAt: Date;

  static from(user: CmsUser): CmsUserResponseDto {
    return {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      role: user.role,
      createdAt: user.createdAt,
    };
  }
}
