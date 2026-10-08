import { ApiProperty } from '@nestjs/swagger';
import { CMS_ROLES, type CmsRole } from '../../domain/cms-role.js';

/** The authenticated CMS account. Never includes the password hash. */
export class CurrentAccountDto {
  /** @example "8d0f5c1e-3b2a-4f6d-9c7e-1a2b3c4d5e6f" */
  id: string;

  /** @example "admin@bluty.dev" */
  email: string;

  /** @example "Ana Gómez" */
  fullName: string;

  @ApiProperty({ enum: CMS_ROLES, example: 'super_admin' })
  role: CmsRole;

  createdAt: Date;
}
