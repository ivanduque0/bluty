import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  CannotDeleteSelfError,
  CmsUserNotFoundError,
} from '../../domain/cms-user-errors.js';
import { cmsUserSnapshot } from '../../domain/cms-user.js';
import { CmsUsersUnitOfWork } from '../ports/cms-users-unit-of-work.js';

/**
 * Soft delete: the row stays for the audit trail and every session is revoked.
 * Only super admins may call this; the HTTP layer enforces the role.
 */
@Injectable()
export class DeleteCmsUserUseCase {
  constructor(
    private readonly unitOfWork: CmsUsersUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(actor: CmsPrincipal, id: string): Promise<void> {
    if (actor.id === id) throw new CannotDeleteSelfError();
    const now = this.clock.now();

    await this.unitOfWork.run(async (tx) => {
      const user = await tx.users.findActiveById(id);
      if (!user) throw new CmsUserNotFoundError();

      await tx.users.softDelete(id, now);
      await tx.sessions.revokeAllForUser(id, now);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: 'cms_user.delete',
        entityType: 'cms_user',
        entityId: id,
        before: cmsUserSnapshot(user),
      });
    });
  }
}
