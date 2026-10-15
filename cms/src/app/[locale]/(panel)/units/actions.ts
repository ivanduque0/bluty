'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import type { NameFormState } from '@/components/page/name-form-dialog';
import { actionApi, endSession } from '@/lib/api/action-api';

const labelSchema = z.string().trim().min(1).max(60);

/** Creates a unit (no `unitId` in the form) or renames one. */
export async function saveUnit(
  _previous: NameFormState,
  form: FormData,
): Promise<NameFormState> {
  const locale = String(form.get('locale') ?? routing.defaultLocale);
  const contractId = String(form.get('contractId') ?? '');
  const unitId = form.get('unitId') ? String(form.get('unitId')) : undefined;
  const label = String(form.get('name') ?? '');

  const parsed = labelSchema.safeParse(label);
  if (!parsed.success) return { error: 'invalid', value: label };

  const api = (await actionApi()) ?? (await endSession(locale));
  const body = { label: parsed.data };
  const result = await (
    unitId
      ? api.PATCH('/cms/contracts/{contractId}/units/{unitId}', {
          params: { path: { contractId, unitId } },
          body,
        })
      : api.POST('/cms/contracts/{contractId}/units', {
          params: { path: { contractId } },
          body,
        })
  ).catch(() => null);

  if (!result) return { error: 'unavailable', value: label };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    // The list shows the change without a navigation.
    refresh();
    return { saved: true };
  }
  if (status === 409) return { error: 'taken', value: label };
  if (status === 404) return { error: 'not_found', value: label };
  return { error: 'unavailable', value: label };
}

/**
 * Soft-deletes a unit. Returns an error code, or nothing when it worked. The caller
 * reloads or leaves the page: refreshing here would show the deleted unit's own page.
 */
export async function deleteUnit(
  contractId: string,
  unitId: string,
  locale: string,
): Promise<'not_found' | 'unavailable' | undefined> {
  const api = (await actionApi()) ?? (await endSession(locale));
  const result = await api
    .DELETE('/cms/contracts/{contractId}/units/{unitId}', {
      params: { path: { contractId, unitId } },
    })
    .catch(() => null);
  if (!result) return 'unavailable';
  if (result.response.status === 401) return endSession(locale);
  if (!result.response.ok) {
    return result.response.status === 404 ? 'not_found' : 'unavailable';
  }
  return undefined;
}
