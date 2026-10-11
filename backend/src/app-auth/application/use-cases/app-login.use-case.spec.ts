import { InvalidPhoneError } from '../../../memberships/domain/membership-errors.js';
import {
  DeviceMismatchError,
  NotRegisteredError,
} from '../../domain/app-auth-errors.js';
import {
  createAppAuthTestKit,
  REFRESH_TOKEN_TTL_DAYS,
  type AppAuthTestKit,
} from '../testing/in-memory-app-auth.js';
import { AppLoginUseCase, type AppLoginCommand } from './app-login.use-case.js';

const fromMariasPhone: AppLoginCommand = {
  phone: '0412-123-4567',
  deviceIdentifier: 'android-id-maria',
  deviceName: 'Pixel de María',
  platform: 'android',
};

describe('AppLoginUseCase', () => {
  let kit: AppAuthTestKit;
  let login: AppLoginUseCase;

  beforeEach(() => {
    kit = createAppAuthTestKit();
    login = new AppLoginUseCase(kit.accounts, kit.unitOfWork, kit.sessions);
  });

  it('binds the device on the first login and starts a session for it', async () => {
    const user = kit.accounts.seed();

    const tokens = await login.execute(fromMariasPhone);

    const [device] = await kit.devices.listForUser(user.id);
    expect(device).toMatchObject({
      userId: user.id,
      deviceIdentifier: 'android-id-maria',
      deviceName: 'Pixel de María',
      platform: 'android',
      releasedAt: null,
    });
    expect(tokens.accessToken).toBe(`access:${user.id}:${device!.id}`);
    expect(tokens.refreshToken).toMatch(/^[0-9a-f-]{36}\.[A-Za-z0-9_-]{43}$/);
    const [stored] = kit.refreshTokens.activeForDevice(device!.id);
    expect(stored!.expiresAt.getTime() - kit.clock.now().getTime()).toBe(
      REFRESH_TOKEN_TTL_DAYS * 24 * 60 * 60 * 1000,
    );
    expect(kit.userLock.locked).toEqual([user.id]);
  });

  it('lets the bound device log in again without binding another', async () => {
    const user = kit.accounts.seed();
    await login.execute(fromMariasPhone);

    await login.execute(fromMariasPhone);

    expect(await kit.devices.listForUser(user.id)).toHaveLength(1);
  });

  it('rejects another device until the current one is released', async () => {
    const user = kit.accounts.seed();
    await login.execute(fromMariasPhone);
    const otherPhone = { ...fromMariasPhone, deviceIdentifier: 'stranger' };

    await expect(login.execute(otherPhone)).rejects.toBeInstanceOf(
      DeviceMismatchError,
    );

    const current = await kit.devices.findActiveForUser(user.id);
    await kit.devices.release(current!.id, kit.clock.now(), 'staff-1');
    await expect(login.execute(otherPhone)).resolves.toBeDefined();
    expect(
      (await kit.devices.findActiveForUser(user.id))?.deviceIdentifier,
    ).toBe('stranger');
  });

  it('lets suspended members log in', async () => {
    kit.accounts.seed('+584121234567', { suspended: true });

    await expect(login.execute(fromMariasPhone)).resolves.toBeDefined();
  });

  it('rejects unknown numbers and users without memberships, binding nothing', async () => {
    const user = kit.accounts.seed('+584129999999');
    kit.accounts.memberships.set(user.id, []);

    await expect(login.execute(fromMariasPhone)).rejects.toBeInstanceOf(
      NotRegisteredError,
    );
    await expect(
      login.execute({ ...fromMariasPhone, phone: '04129999999' }),
    ).rejects.toBeInstanceOf(NotRegisteredError);
    expect(kit.devices.rows.size).toBe(0);
  });

  it('rejects invalid phone numbers', async () => {
    await expect(
      login.execute({ ...fromMariasPhone, phone: '123' }),
    ).rejects.toBeInstanceOf(InvalidPhoneError);
  });
});
