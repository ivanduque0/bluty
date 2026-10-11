import { describe, expect, it } from 'vitest';
import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  clearSession,
  writeSession,
} from './session-cookies';

function recorder() {
  const set: Record<
    string,
    { value: string; maxAge: number; httpOnly: boolean }
  > = {};
  return {
    set,
    writer: {
      set(
        name: string,
        value: string,
        options: { maxAge: number; httpOnly: boolean },
      ) {
        set[name] = {
          value,
          maxAge: options.maxAge,
          httpOnly: options.httpOnly,
        };
      },
    },
  };
}

describe('session cookies', () => {
  it('stores both tokens in httpOnly cookies, expiring the access one early', () => {
    const { set, writer } = recorder();

    writeSession(writer, {
      accessToken: 'jwt',
      expiresIn: 900,
      refreshToken: 'id.secret',
    });

    expect(set[ACCESS_COOKIE]).toEqual({
      value: 'jwt',
      maxAge: 870,
      httpOnly: true,
    });
    expect(set[REFRESH_COOKIE]).toMatchObject({
      value: 'id.secret',
      httpOnly: true,
    });
  });

  it('clears both cookies', () => {
    const { set, writer } = recorder();

    clearSession(writer);

    expect(set[ACCESS_COOKIE]?.maxAge).toBe(0);
    expect(set[REFRESH_COOKIE]?.maxAge).toBe(0);
  });
});
