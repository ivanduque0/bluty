import { InvalidCredentialsError } from '../../domain/cms-auth-errors.js';
import { hashRefreshSecret } from '../../domain/refresh-token.js';
import {
  createCmsAuthTestKit,
  TEST_PASSWORD as PASSWORD,
  type CmsAuthTestKit,
} from '../testing/in-memory-cms-auth.js';
import { LoginUseCase } from './login.use-case.js';

describe('LoginUseCase', () => {
  let kit: CmsAuthTestKit;
  let login: LoginUseCase;

  beforeEach(() => {
    kit = createCmsAuthTestKit();
    login = new LoginUseCase(
      kit.accounts,
      kit.refreshTokens,
      kit.passwords,
      kit.sessions,
    );
  });

  it('issues an access token and stores only the hash of a new refresh token', async () => {
    const user = kit.accounts.seed('staff');

    const tokens = await login.execute({
      email: user.email,
      password: PASSWORD,
    });

    expect(tokens.accessToken).toBe(`access:${user.id}:staff`);
    expect(tokens.expiresIn).toBe(900);
    const [id, secret] = tokens.refreshToken.split('.');
    const stored = kit.refreshTokens.rows.get(id);
    expect(stored).toMatchObject({
      cmsUserId: user.id,
      tokenHash: hashRefreshSecret(secret),
      revokedAt: null,
    });
    expect(stored?.tokenHash).not.toContain(secret);
  });

  it('sets the refresh token expiry from the session settings', async () => {
    const user = kit.accounts.seed('staff');

    const { refreshToken } = await login.execute({
      email: user.email,
      password: PASSWORD,
    });

    const stored = kit.refreshTokens.rows.get(refreshToken.split('.')[0]);
    expect(stored?.expiresAt).toEqual(
      new Date(kit.clock.now().getTime() + 30 * 24 * 60 * 60 * 1000),
    );
  });

  it('normalises the email', async () => {
    const user = kit.accounts.seed('staff', { email: 'ana@bluty.test' });

    await expect(
      login.execute({ email: '  ANA@Bluty.TEST ', password: PASSWORD }),
    ).resolves.toMatchObject({ accessToken: `access:${user.id}:staff` });
  });

  it.each([
    ['a wrong password', 'staff@bluty.test', 'wrong-password'],
    ['an unknown email', 'nobody@bluty.test', PASSWORD],
  ])('rejects %s with the same error', async (_case, email, password) => {
    kit.accounts.seed('staff');

    await expect(login.execute({ email, password })).rejects.toBeInstanceOf(
      InvalidCredentialsError,
    );
    expect(kit.refreshTokens.rows.size).toBe(0);
  });

  it('rejects deleted users', async () => {
    const user = kit.accounts.seed('staff');
    kit.accounts.markDeleted(user.id);

    await expect(
      login.execute({ email: user.email, password: PASSWORD }),
    ).rejects.toBeInstanceOf(InvalidCredentialsError);
  });
});
