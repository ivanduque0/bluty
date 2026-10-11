import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  FakePasswordHasher,
  TEST_PASSWORD,
} from '../../../cms-auth/application/testing/in-memory-cms-auth.js';
import {
  CannotResetOwnPasswordError,
  CmsUserNotFoundError,
  PasswordUnchangedError,
  WrongCurrentPasswordError,
} from '../../domain/cms-user-errors.js';
import type { CmsUser } from '../../domain/cms-user.js';
import {
  createCmsUsersTestKit,
  type CmsUsersTestKit,
} from '../testing/in-memory-cms-users.js';
import {
  ChangeOwnPasswordUseCase,
  ResetCmsUserPasswordUseCase,
} from './cms-user-password.use-cases.js';

const NEW_PASSWORD = 'a-brand-new-password';

describe('CMS user passwords', () => {
  let kit: CmsUsersTestKit;
  let admin: CmsUser;
  let staff: CmsUser;
  const principal = (user: CmsUser): CmsPrincipal => ({
    id: user.id,
    role: user.role,
  });
  /** Two open sessions, e.g. a laptop and a phone. */
  const openSessions = async (user: CmsUser) => {
    await kit.sessions.start(principal(user), kit.refreshTokens);
    await kit.sessions.start(principal(user), kit.refreshTokens);
  };

  beforeEach(() => {
    kit = createCmsUsersTestKit();
    admin = kit.users.seed('super_admin');
    staff = kit.users.seed('staff', { email: 'ops@bluty.test' });
  });

  describe('ChangeOwnPasswordUseCase', () => {
    let change: ChangeOwnPasswordUseCase;

    beforeEach(() => {
      change = new ChangeOwnPasswordUseCase(
        kit.unitOfWork,
        kit.passwords,
        kit.clock,
        kit.sessions,
        kit.refreshTokens,
      );
    });

    it('sets the new password, ends every session and starts a fresh one', async () => {
      await openSessions(staff);

      const tokens = await change.execute(principal(staff), {
        currentPassword: TEST_PASSWORD,
        newPassword: NEW_PASSWORD,
      });

      expect(kit.users.rows.get(staff.id)?.passwordHash).toBe(
        FakePasswordHasher.hashOf(NEW_PASSWORD),
      );
      // Only the session just returned is still open.
      const active = kit.refreshTokens.activeForUser(staff.id);
      expect(active).toHaveLength(1);
      expect(tokens.refreshToken.startsWith(`${active[0]!.id}.`)).toBe(true);
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          actorId: staff.id,
          action: 'cms_user.change_password',
          entityId: staff.id,
        }),
      ]);
      expect(JSON.stringify(kit.audit.entries)).not.toContain('hashed:');
    });

    it('refuses a wrong current password, changing nothing', async () => {
      await openSessions(staff);

      await expect(
        change.execute(principal(staff), {
          currentPassword: 'not-my-password',
          newPassword: NEW_PASSWORD,
        }),
      ).rejects.toBeInstanceOf(WrongCurrentPasswordError);
      expect(kit.users.rows.get(staff.id)?.passwordHash).toBe(
        FakePasswordHasher.hashOf(TEST_PASSWORD),
      );
      expect(kit.refreshTokens.activeForUser(staff.id)).toHaveLength(2);
      expect(kit.audit.entries).toEqual([]);
    });

    it('refuses the same password again', async () => {
      await expect(
        change.execute(principal(staff), {
          currentPassword: TEST_PASSWORD,
          newPassword: TEST_PASSWORD,
        }),
      ).rejects.toBeInstanceOf(PasswordUnchangedError);
    });

    it('refuses a deleted account', async () => {
      await kit.users.softDelete(staff.id, kit.clock.now());

      await expect(
        change.execute(principal(staff), {
          currentPassword: TEST_PASSWORD,
          newPassword: NEW_PASSWORD,
        }),
      ).rejects.toBeInstanceOf(CmsUserNotFoundError);
    });
  });

  describe('ResetCmsUserPasswordUseCase', () => {
    let reset: ResetCmsUserPasswordUseCase;

    beforeEach(() => {
      reset = new ResetCmsUserPasswordUseCase(
        kit.unitOfWork,
        kit.passwords,
        kit.clock,
      );
    });

    it("sets another user's password without the old one and ends their sessions", async () => {
      await openSessions(staff);
      await openSessions(admin);

      await reset.execute(principal(admin), staff.id, NEW_PASSWORD);

      expect(kit.users.rows.get(staff.id)?.passwordHash).toBe(
        FakePasswordHasher.hashOf(NEW_PASSWORD),
      );
      expect(kit.refreshTokens.activeForUser(staff.id)).toHaveLength(0);
      // The admin's own sessions are untouched.
      expect(kit.refreshTokens.activeForUser(admin.id)).toHaveLength(2);
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          actorId: admin.id,
          action: 'cms_user.reset_password',
          entityId: staff.id,
        }),
      ]);
      expect(JSON.stringify(kit.audit.entries)).not.toContain('hashed:');
    });

    it('refuses your own account, which needs the current password', async () => {
      await expect(
        reset.execute(principal(admin), admin.id, NEW_PASSWORD),
      ).rejects.toBeInstanceOf(CannotResetOwnPasswordError);
    });

    it('refuses an unknown or deleted user', async () => {
      await kit.users.softDelete(staff.id, kit.clock.now());

      await expect(
        reset.execute(principal(admin), staff.id, NEW_PASSWORD),
      ).rejects.toBeInstanceOf(CmsUserNotFoundError);
      expect(kit.audit.entries).toEqual([]);
    });
  });
});
