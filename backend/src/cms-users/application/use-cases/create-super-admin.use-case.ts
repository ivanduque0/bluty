import { Injectable } from '@nestjs/common';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { normalizeEmail } from '../../../shared/domain/email.js';
import { CmsEmailTakenError } from '../../domain/cms-user-errors.js';
import type { CmsUser } from '../../domain/cms-user.js';
import { CmsUserRepository } from '../ports/cms-user.repository.js';

export interface CreateSuperAdminCommand {
  email: string;
  fullName: string;
  password: string;
}

/** Bootstrap from the command line: the CMS has no sign-up, so the first super admin is created here. */
@Injectable()
export class CreateSuperAdminUseCase {
  constructor(
    private readonly users: CmsUserRepository,
    private readonly passwords: PasswordHasher,
  ) {}

  async execute(command: CreateSuperAdminCommand): Promise<CmsUser> {
    const email = normalizeEmail(command.email);
    if (await this.users.existsByEmail(email)) throw new CmsEmailTakenError();

    return this.users.create({
      email,
      fullName: command.fullName.trim(),
      role: 'super_admin',
      passwordHash: await this.passwords.hash(command.password),
    });
  }
}
