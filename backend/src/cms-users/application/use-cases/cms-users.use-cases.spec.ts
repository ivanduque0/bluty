import {
  CannotDeleteSelfError,
  CmsEmailTakenError,
  CmsUserNotFoundError,
} from '../../domain/cms-user-errors.js';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  createCmsUsersTestKit,
  type CmsUsersTestKit,
} from '../testing/in-memory-cms-users.js';
import { CreateCmsUserUseCase } from './create-cms-user.use-case.js';
import { CreateSuperAdminUseCase } from './create-super-admin.use-case.js';
import { DeleteCmsUserUseCase } from './delete-cms-user.use-case.js';
import { ListCmsUsersUseCase } from './list-cms-users.use-case.js';

describe('CMS user use cases', () => {
  let kit: CmsUsersTestKit;
  let actor: CmsPrincipal;

  beforeEach(() => {
    kit = createCmsUsersTestKit();
    const admin = kit.users.seed('super_admin');
    actor = { id: admin.id, role: admin.role };
  });

  describe('CreateCmsUserUseCase', () => {
    const command = {
      email: '  New.Staff@Bluty.TEST ',
      fullName: '  New Staff ',
      role: 'staff' as const,
      password: 'a-strong-initial-password',
    };
    let create: CreateCmsUserUseCase;

    beforeEach(() => {
      create = new CreateCmsUserUseCase(kit.unitOfWork, kit.passwords);
    });

    it('creates a normalised user with a hashed password and audits it', async () => {
      const user = await create.execute(actor, command);

      expect(user).toMatchObject({
        email: 'new.staff@bluty.test',
        fullName: 'New Staff',
        role: 'staff',
        passwordHash: 'hashed:a-strong-initial-password',
      });
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          actorType: 'cms_user',
          actorId: actor.id,
          action: 'cms_user.create',
          entityId: user.id,
        }),
      ]);
      expect(JSON.stringify(kit.audit.entries)).not.toContain('hashed:');
    });

    it('rejects an email that is already used, even by a deleted user', async () => {
      kit.users.seed('staff', {
        email: 'new.staff@bluty.test',
        deletedAt: new Date('2026-01-01T00:00:00Z'),
      });

      await expect(create.execute(actor, command)).rejects.toBeInstanceOf(
        CmsEmailTakenError,
      );
      expect(kit.audit.entries).toHaveLength(0);
    });
  });

  describe('DeleteCmsUserUseCase', () => {
    let remove: DeleteCmsUserUseCase;

    beforeEach(() => {
      remove = new DeleteCmsUserUseCase(kit.unitOfWork, kit.clock);
    });

    it('soft-deletes the user, revokes all their sessions and audits it', async () => {
      const staff = kit.users.seed('staff');
      await kit.sessions.start(staff, kit.refreshTokens);
      await kit.sessions.start(staff, kit.refreshTokens);

      await remove.execute(actor, staff.id);

      expect(kit.users.rows.get(staff.id)?.deletedAt).toEqual(kit.clock.now());
      expect(kit.refreshTokens.activeForUser(staff.id)).toHaveLength(0);
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          action: 'cms_user.delete',
          entityId: staff.id,
          before: expect.objectContaining({ email: staff.email }),
        }),
      ]);
    });

    it('does not let users delete themselves', async () => {
      await expect(remove.execute(actor, actor.id)).rejects.toBeInstanceOf(
        CannotDeleteSelfError,
      );
    });

    it('fails for unknown or already deleted users, changing nothing', async () => {
      const deleted = kit.users.seed('staff', {
        deletedAt: new Date('2026-01-01T00:00:00Z'),
      });

      await expect(remove.execute(actor, deleted.id)).rejects.toBeInstanceOf(
        CmsUserNotFoundError,
      );
      await expect(remove.execute(actor, 'unknown-id')).rejects.toBeInstanceOf(
        CmsUserNotFoundError,
      );
      expect(kit.audit.entries).toHaveLength(0);
    });
  });

  describe('ListCmsUsersUseCase', () => {
    it('only returns active users', async () => {
      kit.users.seed('staff', {
        email: 'deleted@bluty.test',
        deletedAt: new Date('2026-01-01T00:00:00Z'),
      });

      const listed = await new ListCmsUsersUseCase(kit.users).execute();

      expect(listed.map((user) => user.id)).toEqual([actor.id]);
    });
  });

  describe('CreateSuperAdminUseCase', () => {
    it('creates a super admin and refuses duplicates', async () => {
      const bootstrap = new CreateSuperAdminUseCase(kit.users, kit.passwords);

      const admin = await bootstrap.execute({
        email: 'Owner@Bluty.test',
        fullName: 'Owner',
        password: 'generated-password',
      });

      expect(admin).toMatchObject({
        email: 'owner@bluty.test',
        role: 'super_admin',
      });
      await expect(
        bootstrap.execute({
          email: 'owner@bluty.test',
          fullName: 'Owner',
          password: 'x',
        }),
      ).rejects.toBeInstanceOf(CmsEmailTakenError);
    });
  });
});
