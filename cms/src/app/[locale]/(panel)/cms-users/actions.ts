'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';
import { newPasswordProblem, type NewPasswordProblem } from '@/lib/password';

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

const userSchema = z.object({
  fullName: z.string().trim().min(2).max(120),
  email: z.email().max(254),
  role: z.enum(['super_admin', 'staff', 'technician']),
  // OWASP: 12+ characters; spaces count (passphrases are welcome).
  password: z.string().min(12).max(128),
});

type UserField = keyof typeof userSchema.shape;

export type CreateUserState = {
  saved?: boolean;
  error?: 'forbidden' | 'unavailable';
  invalid?: UserField[];
  /** The email belongs to another CMS user, deleted ones included. */
  emailTaken?: boolean;
};

/** Creates a CMS account with an initial password. Super admins only (the API checks). */
export async function createCmsUser(
  _previous: CreateUserState,
  form: FormData,
): Promise<CreateUserState> {
  const locale = String(form.get('locale') ?? routing.defaultLocale);
  const parsed = userSchema.safeParse({
    fullName: form.get('fullName') ?? '',
    email: String(form.get('email') ?? '')
      .trim()
      .toLowerCase(),
    role: form.get('role') ?? '',
    password: form.get('password') ?? '',
  });
  if (!parsed.success) {
    return {
      invalid: [
        ...new Set(parsed.error.issues.map((issue) => issue.path[0])),
      ] as UserField[],
    };
  }

  const api = await withApi(locale);
  const result = await api
    .POST('/cms/users', { body: parsed.data })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  if (status === 409) return { emailTaken: true };
  return { error: status === 403 ? 'forbidden' : 'unavailable' };
}

/**
 * Deletes a CMS account and ends all its sessions. Returns an error code, or nothing
 * when it worked. Deleting yourself is refused by the API (and not offered).
 */
export async function deleteCmsUser(
  id: string,
  locale: string,
): Promise<'forbidden' | 'self' | 'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const result = await api
    .DELETE('/cms/users/{id}', { params: { path: { id } } })
    .catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return undefined;
  }
  const code = (result.error as { code?: string } | undefined)?.code;
  if (code === 'CANNOT_DELETE_SELF') return 'self';
  if (status === 403) return 'forbidden';
  return status === 404 ? 'not_found' : 'unavailable';
}

export type SetPasswordState = {
  saved?: boolean;
  error?: 'forbidden' | 'not_found' | 'unavailable';
  problem?: NewPasswordProblem;
};

/**
 * A super admin sets another CMS user's password, typed twice. All that user's sessions
 * end. Your own password is changed from "My account", with the current one.
 */
export async function setCmsUserPassword(
  _previous: SetPasswordState,
  form: FormData,
): Promise<SetPasswordState> {
  const locale = String(form.get('locale') ?? routing.defaultLocale);
  const id = String(form.get('id') ?? '');
  const newPassword = String(form.get('newPassword') ?? '');
  const problem = newPasswordProblem(
    newPassword,
    String(form.get('confirmation') ?? ''),
  );
  if (problem) return { problem };

  const api = await withApi(locale);
  const result = await api
    .PUT('/cms/users/{id}/password', {
      params: { path: { id } },
      body: { newPassword },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) return { saved: true };
  if (status === 403) return { error: 'forbidden' };
  return { error: status === 404 ? 'not_found' : 'unavailable' };
}
