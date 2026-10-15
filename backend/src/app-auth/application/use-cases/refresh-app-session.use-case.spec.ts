import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  DeviceMismatchError,
  InvalidAppRefreshTokenError,
  NoActiveDeviceError,
  NotRegisteredError,
} from '../../domain/app-auth-errors.js';
import {
  createAppAuthTestKit,
  REFRESH_TOKEN_TTL_DAYS,
  type AppAuthTestKit,
} from '../testing/in-memory-app-auth.js';
import { REFRESH_REUSE_GRACE_MS } from '../../../shared/domain/refresh-token.js';
import { AppLoginUseCase } from './app-login.use-case.js';
import { AppLogoutUseCase } from './app-logout.use-case.js';
import { RefreshAppSessionUseCase } from './refresh-app-session.use-case.js';
import {
  ListUserDevicesUseCase,
  ReleaseUserDeviceUseCase,
} from './user-device.use-cases.js';

const DAY_MS = 24 * 60 * 60 * 1000;
const DEVICE = 'android-id-maria';
const staff: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('app sessions', () => {
  let kit: AppAuthTestKit;
  let refresh: RefreshAppSessionUseCase;
  let userId: string;
  let refreshToken: string;

  beforeEach(async () => {
    kit = createAppAuthTestKit();
    refresh = new RefreshAppSessionUseCase(
      kit.accounts,
      kit.devices,
      kit.refreshTokens,
      kit.unitOfWork,
      kit.sessions,
      kit.clock,
    );
    userId = kit.accounts.seed().id;
    ({ refreshToken } = await new AppLoginUseCase(
      kit.accounts,
      kit.unitOfWork,
      kit.sessions,
    ).execute({
      phone: '04121234567',
      deviceIdentifier: DEVICE,
      deviceName: null,
      platform: 'android',
    }));
  });

  const deviceId = async () =>
    (await kit.devices.findActiveForUser(userId))!.id;

  describe('refreshing', () => {
    it('rotates the token and starts a new full window, so active users stay logged in', async () => {
      kit.clock.advanceBy(80 * DAY_MS);

      const next = await refresh.execute(refreshToken, DEVICE);

      const active = kit.refreshTokens.activeForDevice(await deviceId());
      expect(active).toHaveLength(1);
      expect(next.refreshToken.startsWith(active[0]!.id)).toBe(true);
      expect(active[0]!.expiresAt.getTime() - kit.clock.now().getTime()).toBe(
        REFRESH_TOKEN_TTL_DAYS * DAY_MS,
      );
    });

    it('expires after the window without use', async () => {
      kit.clock.advanceBy(REFRESH_TOKEN_TTL_DAYS * DAY_MS);

      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(InvalidAppRefreshTokenError);
    });

    it('ends every session of the device when a rotated token is reused', async () => {
      const next = await refresh.execute(refreshToken, DEVICE);
      kit.clock.advanceBy(REFRESH_REUSE_GRACE_MS);

      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(InvalidAppRefreshTokenError);
      await expect(
        refresh.execute(next.refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(InvalidAppRefreshTokenError);
    });

    it('refuses a token rotated seconds ago without ending the session (a race)', async () => {
      const next = await refresh.execute(refreshToken, DEVICE);
      kit.clock.advanceBy(REFRESH_REUSE_GRACE_MS - 1);

      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(InvalidAppRefreshTokenError);
      await expect(
        refresh.execute(next.refreshToken, DEVICE),
      ).resolves.toBeDefined();
    });

    it('requires the identifier of the bound device', async () => {
      await expect(
        refresh.execute(refreshToken, 'another-phone'),
      ).rejects.toBeInstanceOf(DeviceMismatchError);
      // The token was not used up by the failed attempt.
      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).resolves.toBeDefined();
    });

    it('stops when the user no longer belongs to any unit', async () => {
      kit.accounts.memberships.set(userId, []);

      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(NotRegisteredError);
    });

    it('rejects malformed and unknown tokens', async () => {
      for (const token of [
        'nope',
        `${crypto.randomUUID()}.${'a'.repeat(43)}`,
      ]) {
        await expect(refresh.execute(token, DEVICE)).rejects.toBeInstanceOf(
          InvalidAppRefreshTokenError,
        );
      }
    });
  });

  it('logs out by revoking the token, keeping the device bound', async () => {
    await new AppLogoutUseCase(kit.refreshTokens, kit.clock).execute(
      refreshToken,
    );

    await expect(refresh.execute(refreshToken, DEVICE)).rejects.toBeInstanceOf(
      InvalidAppRefreshTokenError,
    );
    expect(await kit.devices.findActiveForUser(userId)).not.toBeNull();
  });

  it('refuses a logged-out token without ending the session started since', async () => {
    await new AppLogoutUseCase(kit.refreshTokens, kit.clock).execute(
      refreshToken,
    );
    const again = await new AppLoginUseCase(
      kit.accounts,
      kit.unitOfWork,
      kit.sessions,
    ).execute({
      phone: '04121234567',
      deviceIdentifier: DEVICE,
      deviceName: null,
      platform: 'android',
    });

    // An old copy of the token is just refused: it was never rotated, so not stolen.
    await expect(refresh.execute(refreshToken, DEVICE)).rejects.toBeInstanceOf(
      InvalidAppRefreshTokenError,
    );
    await expect(
      refresh.execute(again.refreshToken, DEVICE),
    ).resolves.toBeDefined();
  });

  describe('releasing the device from the CMS', () => {
    let release: ReleaseUserDeviceUseCase;

    beforeEach(() => {
      release = new ReleaseUserDeviceUseCase(
        kit.accounts,
        kit.unitOfWork,
        kit.clock,
      );
    });

    it('releases it, ends its sessions and audits it without the identifier', async () => {
      const id = await deviceId();

      await release.execute(staff, userId);

      expect(kit.devices.rows.get(id)).toMatchObject({
        releasedAt: kit.clock.now(),
        releasedById: staff.id,
      });
      expect(kit.refreshTokens.activeForDevice(id)).toEqual([]);
      const entry = kit.audit.entries.at(-1);
      expect(entry).toMatchObject({
        actorType: 'cms_user',
        actorId: staff.id,
        action: 'user_device.release',
        entityId: id,
      });
      expect(JSON.stringify(entry)).not.toContain(DEVICE);
      await expect(
        refresh.execute(refreshToken, DEVICE),
      ).rejects.toBeInstanceOf(InvalidAppRefreshTokenError);
    });

    it('fails when there is nothing to release, and keeps the history', async () => {
      await release.execute(staff, userId);

      await expect(release.execute(staff, userId)).rejects.toBeInstanceOf(
        NoActiveDeviceError,
      );
      expect(
        await new ListUserDevicesUseCase(kit.accounts, kit.devices).execute(
          userId,
        ),
      ).toHaveLength(1);
    });
  });
});
