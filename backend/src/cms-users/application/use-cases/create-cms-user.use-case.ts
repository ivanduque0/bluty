import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import type { CmsRole } from '../../../cms-auth/domain/cms-role.js';
import { normalizeEmail } from '../../../shared/domain/email.js';
import { CmsEmailTakenError } from '../../domain/cms-user-errors.js';
import { cmsUserSnapshot, type CmsUser } from '../../domain/cms-user.js';
import { CmsUsersUnitOfWork } from '../ports/cms-users-unit-of-work.js';

export interface CreateCmsUserCommand {
  email: string;
  fullName: string;
  role: CmsRole;
  password: string;
}

/** Only super admins may call this; the HTTP layer enforces the role. */
@Injectable()
export class CreateCmsUserUseCase {
  constructor(
    private readonly unitOfWork: CmsUsersUnitOfWork,
    private readonly passwords: PasswordHasher,
  ) {}

  async execute(
    actor: CmsPrincipal,
    command: CreateCmsUserCommand,
  ): Promise<CmsUser> {
    const email = normalizeEmail(command.email);
    const passwordHash = await this.passwords.hash(command.password);

    return this.unitOfWork.run(async (tx) => {
      if (await tx.users.existsByEmail(email)) throw new CmsEmailTakenError();

      const user = await tx.users.create({
        email,
        fullName: command.fullName.trim(),
        role: command.role,
        passwordHash,
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: 'cms_user.create',
        entityType: 'cms_user',
        entityId: user.id,
        after: cmsUserSnapshot(user),
      });
      return user;
    });
  }
}
