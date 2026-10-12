import type { ExecutionContext } from '@nestjs/common';
import {
  byClientIp,
  byCmsUser,
  byLoginEmail,
  byRefreshSession,
} from './cms-rate-limits.js';

const context = {} as ExecutionContext;
const ID = '3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70';
// Same shape as a real secret: 43 base64url characters.
const SECRET = 'p7Qy0p3T2rN9cVhK4mZ1sXwB8uJ5aLfE6dGiOtRyHnM';

describe('CMS rate limit keys', () => {
  it('counts logins per email, however it is typed', async () => {
    const key = (email: unknown) =>
      byLoginEmail({ ip: '10.0.0.1', body: { email } }, context);

    expect(await key(' Ana@Bluty.dev ')).toBe('cms-login:ana@bluty.dev');
    expect(await key('ana@bluty.dev')).toBe(await key('ANA@bluty.dev'));
    expect(await key('luis@bluty.dev')).not.toBe(await key('ana@bluty.dev'));
  });

  it('counts refreshes per session, by the token id only', async () => {
    const key = await byRefreshSession(
      { ip: '10.0.0.1', body: { refreshToken: `${ID}.${SECRET}` } },
      context,
    );

    expect(key).toBe(`cms-refresh:${ID}`);
    expect(key).not.toContain(SECRET);
  });

  it('counts per logged-in user behind the JWT guard', async () => {
    expect(
      await byCmsUser(
        { ip: '10.0.0.1', cmsPrincipal: { id: 'user-1', role: 'staff' } },
        context,
      ),
    ).toBe('cms-user:user-1');
  });

  it('counts per browser IP when the CMS forwarded it', async () => {
    expect(
      await byClientIp({ ip: '10.0.0.1', clientIp: '200.1.1.1' }, context),
    ).toBe('ip:200.1.1.1');
    expect(await byClientIp({ ip: '10.0.0.1' }, context)).toBe('ip:10.0.0.1');
  });

  it('falls back to the IP when the field is missing or malformed', async () => {
    const request = {
      ip: '10.0.0.1',
      body: { email: 42, refreshToken: 'garbage' },
    };

    expect(await byLoginEmail(request, context)).toBe('ip:10.0.0.1');
    expect(await byRefreshSession(request, context)).toBe('ip:10.0.0.1');
    expect(await byCmsUser(request, context)).toBe('ip:10.0.0.1');
  });
});
