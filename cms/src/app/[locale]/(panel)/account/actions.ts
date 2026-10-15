'use server';

import { routing } from '@/i18n/routing';
import { cookies } from 'next/headers';
import { actionApi, endSession } from '@/lib/api/action-api';
import { newPasswordProblem, type NewPasswordProblem } from '@/lib/password';
import { writeSession } from '@/lib/session/session-cookies';

export type ChangePasswordState = {
  saved?: boolean;
  error?: 'too_many_attempts' | 'unavailable';
  /** The current password typed to confirm the change is wrong. */
  wrongCurrent?: boolean;
  /** The new one is the same as the current one. */
  unchanged?: boolean;
  problem?: NewPasswordProblem;
};

/**
 * Changes your own password. The API ends every session and returns a fresh one, kept in
 * the cookies so you stay logged in here; other browsers and devices are logged out.
 */
export async function changeOwnPassword(
  _previous: ChangePasswordState,
  form: FormData,
): Promise<ChangePasswordState> {
  const locale = String(form.get('locale') ?? routing.defaultLocale);
  const currentPassword = String(form.get('currentPassword') ?? '');
  const newPassword = String(form.get('newPassword') ?? '');
  const problem = newPasswordProblem(
    newPassword,
    String(form.get('confirmation') ?? ''),
  );
  if (problem) return { problem };
  if (!currentPassword) return { wrongCurrent: true };

  const api = (await actionApi()) ?? (await endSession(locale));
  const result = await api
    .POST('/cms/users/me/password', { body: { currentPassword, newPassword } })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.data) {
    writeSession(await cookies(), result.data);
    return { saved: true };
  }
  if (status === 429) return { error: 'too_many_attempts' };
  const code = (result.error as { code?: string } | undefined)?.code;
  if (code === 'WRONG_CURRENT_PASSWORD') return { wrongCurrent: true };
  if (code === 'PASSWORD_UNCHANGED') return { unchanged: true };
  return { error: 'unavailable' };
}
