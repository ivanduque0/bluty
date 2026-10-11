'use server';

import { refresh } from 'next/cache';
import { z } from 'zod';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';
import type { components } from '@/lib/api/schema';
import type { ScheduleWindow } from '@/lib/schedule';

export type MemberRole = components['schemas']['AddMemberDto']['role'];
export type PhoneLookup = components['schemas']['PhoneLookupResponseDto'];

const ROLES = ['primary', 'secondary', 'employee'] as const;

type Result = {
  data?: unknown;
  error?: unknown;
  response: Response;
};

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

const errorCode = (result: Result) =>
  (result.error as { code?: string } | undefined)?.code;

/** First step of adding a member: is the phone valid, known, already in the unit? */
export async function lookupPhone(
  contractId: string,
  unitId: string,
  phone: string,
  locale: string,
): Promise<
  | { lookup: PhoneLookup; error?: undefined }
  | { error: 'invalid_phone' | 'not_found' | 'unavailable' }
> {
  if (!phone.trim()) return { error: 'invalid_phone' };
  const api = await withApi(locale);
  const result = await api
    .GET('/cms/contracts/{contractId}/units/{unitId}/members/lookup', {
      params: { path: { contractId, unitId }, query: { phone } },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.data) return { lookup: result.data };
  // 400: INVALID_PHONE, or a phone too long for the API's validation.
  if (status === 400) return { error: 'invalid_phone' };
  return { error: status === 404 ? 'not_found' : 'unavailable' };
}

const addSchema = z.object({
  phone: z.string().trim().min(1).max(32),
  role: z.enum(ROLES),
  // Only sent for a phone without an account.
  fullName: z.string().trim().min(2).max(120).optional(),
  email: z.union([z.literal(''), z.email().max(254)]).optional(),
});

export type AddMemberState = {
  saved?: boolean;
  error?:
    | 'limit'
    | 'already_in_unit'
    | 'email_taken'
    | 'invalid_phone'
    | 'not_found'
    | 'unavailable';
  /** Fields that failed validation. */
  invalid?: ('fullName' | 'email' | 'role')[];
};

/** Second step: adds the person with a role (access at any time; schedules come later). */
export async function addMember(
  _previous: AddMemberState,
  form: FormData,
): Promise<AddMemberState> {
  const locale = String(form.get('locale') ?? 'es');
  const contractId = String(form.get('contractId') ?? '');
  const unitId = String(form.get('unitId') ?? '');
  const parsed = addSchema.safeParse({
    phone: form.get('phone') ?? '',
    role: form.get('role') ?? '',
    fullName: form.get('fullName') ?? undefined,
    email: form.get('email') ?? undefined,
  });
  if (!parsed.success) {
    return {
      invalid: [
        ...new Set(parsed.error.issues.map((issue) => issue.path[0])),
      ] as AddMemberState['invalid'],
    };
  }
  const { phone, role, fullName, email } = parsed.data;

  const api = await withApi(locale);
  const result = await api
    .POST('/cms/contracts/{contractId}/units/{unitId}/members', {
      params: { path: { contractId, unitId } },
      body: { phone, role, fullName, email: email || undefined },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  switch (errorCode(result)) {
    case 'MEMBER_LIMIT_EXCEEDED':
      return { error: 'limit' };
    case 'MEMBER_ALREADY_IN_UNIT':
      return { error: 'already_in_unit' };
    case 'EMAIL_TAKEN':
      return { error: 'email_taken', invalid: ['email'] };
    case 'FULL_NAME_REQUIRED':
      return { invalid: ['fullName'] };
    case 'INVALID_PHONE':
      return { error: 'invalid_phone' };
  }
  return { error: status === 404 ? 'not_found' : 'unavailable' };
}

export type ChangeRoleState = {
  saved?: boolean;
  error?: 'limit' | 'not_found' | 'unavailable';
};

/** Moves a member to another role; it must fit within that role's limit. */
export async function changeRole(
  _previous: ChangeRoleState,
  form: FormData,
): Promise<ChangeRoleState> {
  const locale = String(form.get('locale') ?? 'es');
  const contractId = String(form.get('contractId') ?? '');
  const unitId = String(form.get('unitId') ?? '');
  const membershipId = String(form.get('membershipId') ?? '');
  const role = z.enum(ROLES).safeParse(form.get('role'));
  if (!role.success) return { error: 'unavailable' };

  const api = await withApi(locale);
  const result = await api
    .PATCH(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
      {
        params: { path: { contractId, unitId, membershipId } },
        body: { role: role.data },
      },
    )
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  if (errorCode(result) === 'MEMBER_LIMIT_EXCEEDED') return { error: 'limit' };
  return { error: status === 404 ? 'not_found' : 'unavailable' };
}

type MemberChange = 'suspend' | 'reactivate' | 'remove';

/**
 * Suspends, reactivates or removes a member. Returns an error code, or nothing when it
 * worked. Suspending someone already suspended (or the reverse) counts as done: another
 * admin, or a primary member from the app, got there first.
 */
export async function changeMember(
  change: MemberChange,
  ids: { contractId: string; unitId: string; membershipId: string },
  locale: string,
): Promise<'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const params = { params: { path: ids } };
  const request =
    change === 'remove'
      ? api.DELETE(
          '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
          params,
        )
      : api.POST(
          change === 'suspend'
            ? '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}/suspend'
            : '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}/reactivate',
          params,
        );
  const result = await request.catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok || status === 409) {
    refresh();
    return undefined;
  }
  return status === 404 ? 'not_found' : 'unavailable';
}

/**
 * Replaces a member's schedule; null gives access at any time again. Returns an error
 * code, or nothing when it worked.
 */
export async function saveSchedule(
  ids: { contractId: string; unitId: string; membershipId: string },
  schedule: ScheduleWindow[] | null,
  locale: string,
): Promise<'invalid' | 'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const result = await api
    .PATCH(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
      { params: { path: ids }, body: { schedule } },
    )
    .catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return undefined;
  }
  // INVALID_SCHEDULE, e.g. the member became primary meanwhile.
  if (status === 400) return 'invalid';
  return status === 404 ? 'not_found' : 'unavailable';
}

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
