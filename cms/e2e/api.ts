import { randomUUID } from 'node:crypto';
import { request, type APIRequestContext } from '@playwright/test';
import { E2E } from './env';

/**
 * Prepares data straight through the API, so each test only clicks through what it tests.
 * One admin token per test run: login is rate-limited per email.
 */
let admin: Promise<APIRequestContext> | undefined;

function adminApi(): Promise<APIRequestContext> {
  admin ??= (async () => {
    const anonymous = await request.newContext({
      baseURL: `http://localhost:${E2E.apiPort}`,
    });
    const response = await anonymous.post('/cms/auth/login', {
      data: { email: E2E.admin.email, password: E2E.admin.password },
    });
    if (!response.ok())
      throw new Error(`Admin login failed: ${response.status()}`);
    const { accessToken } = (await response.json()) as { accessToken: string };
    await anonymous.dispose();
    return request.newContext({
      baseURL: `http://localhost:${E2E.apiPort}`,
      extraHTTPHeaders: { Authorization: `Bearer ${accessToken}` },
    });
  })();
  return admin;
}

async function created(path: string, data: object): Promise<string> {
  const response = await (await adminApi()).post(path, { data });
  if (!response.ok()) {
    throw new Error(
      `POST ${path}: ${response.status()} ${await response.text()}`,
    );
  }
  return ((await response.json()) as { id: string }).id;
}

/** A unique suffix, so tests never depend on each other's data. */
export const unique = () => randomUUID().slice(0, 6);

async function sent(method: 'put', path: string, data: object) {
  const response = await (await adminApi())[method](path, { data });
  if (!response.ok()) {
    throw new Error(
      `${method} ${path}: ${response.status()} ${await response.text()}`,
    );
  }
}

export const seed = {
  /** A staff account with a known password. */
  cmsUser: (email: string, password: string) =>
    created('/cms/users', {
      email,
      fullName: 'E2E Staff',
      role: 'staff',
      password,
    }),
  contract: (name: string) =>
    created('/cms/contracts', { name, timezone: 'America/Caracas' }),
  unit: (contractId: string, label: string) =>
    created(`/cms/contracts/${contractId}/units`, { label }),
  gate: (contractId: string, name: string) =>
    created(`/cms/contracts/${contractId}/gates`, { name }),
  member: (
    contractId: string,
    unitId: string,
    member: { fullName: string; phone: string; role: string },
  ) => created(`/cms/contracts/${contractId}/units/${unitId}/members`, member),
};

/**
 * Opening attempts as the app reports them: logs in as the member's phone, then uploads
 * the events. The only way events reach the access log.
 */
export async function reportEvents(
  phone: string,
  events: {
    gateId: string;
    membershipId: string;
    /** Entering by default. */
    direction?: 'entry' | 'exit';
    result: 'granted' | 'denied';
    reason?: string;
    snapshot: {
      userFullName: string;
      userPhone: string;
      unitLabel: string;
      contractName: string;
      gateName: string;
    };
  }[],
): Promise<void> {
  const deviceIdentifier = `e2e-device-${unique()}`;
  const app = await request.newContext({
    baseURL: `http://localhost:${E2E.apiPort}`,
  });
  const login = await app.post('/app/auth/login', {
    data: { phone, deviceIdentifier, platform: 'android' },
  });
  if (!login.ok()) throw new Error(`App login failed: ${login.status()}`);
  const { accessToken } = (await login.json()) as { accessToken: string };

  const upload = await app.post('/app/events/batch', {
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'X-Device-Identifier': deviceIdentifier,
    },
    data: {
      events: events.map((event) => ({
        eventId: randomUUID(),
        occurredAt: new Date(Date.now() - 60_000).toISOString(),
        direction: 'entry',
        ...event,
      })),
    },
  });
  if (!upload.ok()) throw new Error(`Upload failed: ${await upload.text()}`);
  await app.dispose();
}

/** As a super admin would from the CMS: sets the password and ends all their sessions. */
export const setCmsUserPassword = (id: string, newPassword: string) =>
  sent('put', `/cms/users/${id}/password`, { newPassword });
