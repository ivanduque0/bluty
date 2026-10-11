'use server';

import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';
import type { components } from '@/lib/api/schema';

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

const errorCode = (result: { error?: unknown }) =>
  (result.error as { code?: string } | undefined)?.code;

export type UserDevice = components['schemas']['UserDeviceDto'];

/** The phones an app user has been bound to, newest first. */
export async function loadUserDevices(
  userId: string,
  locale: string,
): Promise<
  | { devices: UserDevice[]; error?: undefined }
  | { error: 'not_found' | 'unavailable' }
> {
  const api = await withApi(locale);
  const result = await api
    .GET('/cms/app-users/{userId}/devices', {
      params: { path: { userId } },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.data) return { devices: result.data };
  return { error: status === 404 ? 'not_found' : 'unavailable' };
}

/**
 * Releases the user's current phone: its sessions end and their next login binds the new
 * one. Returns an error code, or nothing when it worked. A phone someone else already
 * released counts as done.
 */
export async function releaseUserDevice(
  userId: string,
  locale: string,
): Promise<'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const result = await api
    .POST('/cms/app-users/{userId}/devices/release', {
      params: { path: { userId } },
    })
    .catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok || errorCode(result) === 'NO_ACTIVE_DEVICE') {
    return undefined;
  }
  return status === 404 ? 'not_found' : 'unavailable';
}
