import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { RefreshTokenRepository } from '../../../cms-auth/application/ports/refresh-token.repository.js';
import {
  SessionIssuer,
  type CmsSessionTokens,
} from '../../../cms-auth/application/session-issuer.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  CannotResetOwnPasswordError,
  CmsUserNotFoundError,
  PasswordUnchangedError,
  WrongCurrentPasswordError,
} from '../../domain/cms-user-errors.js';
import { CmsUsersUnitOfWork } from '../ports/cms-users-unit-of-work.js';

export interface ChangeOwnPasswordCommand {
  currentPassword: string;
  newPassword: string;
}

/**
 * A CMS user changes their own password, confirming it with the current one. Every
 * session ends (a stolen one included) and a fresh one is returned, so the caller stays
 * logged in where they made the change. Audited, without either password.
 */
@Injectable()
export class ChangeOwnPasswordUseCase {
  constructor(
    private readonly unitOfWork: CmsUsersUnitOfWork,
    private readonly passwords: PasswordHasher,
    private readonly clock: Clock,
    private readonly sessions: SessionIssuer,
    private readonly refreshTokens: RefreshTokenRepository,
  ) {}

  async execute(
    actor: CmsPrincipal,
    { currentPassword, newPassword }: ChangeOwnPasswordCommand,
  ): Promise<CmsSessionTokens> {
    const user = await this.unitOfWork.run((tx) =>
      tx.users.findActiveById(actor.id),
    );
    if (!user) throw new CmsUserNotFoundError();
    if (!(await this.passwords.verify(user.passwordHash, currentPassword))) {
      throw new WrongCurrentPasswordError();
    }
    if (await this.passwords.verify(user.passwordHash, newPassword)) {
      throw new PasswordUnchangedError();
    }
    const passwordHash = await this.passwords.hash(newPassword);
    const now = this.clock.now();

    await this.unitOfWork.run(async (tx) => {
      await tx.users.updatePasswordHash(user.id, passwordHash);
      await tx.sessions.revokeAllForUser(user.id, now);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: user.id,
        action: 'cms_user.change_password',
        entityType: 'cms_user',
        entityId: user.id,
      });
    });
    // After the revocation, so the new session isn't among the revoked ones.
    return this.sessions.start(
      { id: user.id, role: user.role },
      this.refreshTokens,
    );
  }
}

/**
 * A super admin sets another CMS user's password, e.g. when they forgot it. Every session
 * of that user ends. Audited, without the password. The HTTP layer enforces the role.
 */
@Injectable()
export class ResetCmsUserPasswordUseCase {
  constructor(
    private readonly unitOfWork: CmsUsersUnitOfWork,
    private readonly passwords: PasswordHasher,
    private readonly clock: Clock,
  ) {}

  async execute(
    actor: CmsPrincipal,
    id: string,
    newPassword: string,
  ): Promise<void> {
    // Otherwise a stolen super admin session could change its password without knowing it.
    if (actor.id === id) throw new CannotResetOwnPasswordError();
    const passwordHash = await this.passwords.hash(newPassword);
    const now = this.clock.now();

    await this.unitOfWork.run(async (tx) => {
      const user = await tx.users.findActiveById(id);
      if (!user) throw new CmsUserNotFoundError();

      await tx.users.updatePasswordHash(id, passwordHash);
      await tx.sessions.revokeAllForUser(id, now);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: 'cms_user.reset_password',
        entityType: 'cms_user',
        entityId: id,
      });
    });
  }
}
