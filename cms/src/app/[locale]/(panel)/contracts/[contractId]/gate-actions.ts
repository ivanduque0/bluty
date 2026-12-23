'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import type { NameFormState } from '@/components/page/name-form-dialog';
import { actionApi, endSession } from '@/lib/api/action-api';

const nameSchema = z.string().trim().min(1).max(80);
const typeSchema = z.enum(['vehicle', 'pedestrian']).optional();

/** Creates a gate (no `gateId` in the form) or changes one's name and type. */
export async function saveGate(
  _previous: NameFormState,
  form: FormData,
): Promise<NameFormState> {
  const locale = String(form.get('locale') ?? routing.defaultLocale);
  const contractId = String(form.get('contractId') ?? '');
  const gateId = form.get('gateId') ? String(form.get('gateId')) : undefined;
  const name = String(form.get('name') ?? '');

  const parsed = nameSchema.safeParse(name);
  if (!parsed.success) return { error: 'invalid', value: name };
  // The form only offers valid types: anything else isn't the user's to fix.
  const type = typeSchema.safeParse(form.get('type') ?? undefined);
  if (!type.success) return { error: 'unavailable', value: name };

  const api = (await actionApi()) ?? (await endSession(locale));
  const body = { name: parsed.data, ...(type.data && { type: type.data }) };
  const result = await (
    gateId
      ? api.PATCH('/cms/contracts/{contractId}/gates/{gateId}', {
          params: { path: { contractId, gateId } },
          body,
        })
      : api.POST('/cms/contracts/{contractId}/gates', {
          params: { path: { contractId } },
          body,
        })
  ).catch(() => null);

  if (!result) return { error: 'unavailable', value: name };
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.response.ok) {
    // The contract page shows the change without a navigation.
    refresh();
    return { saved: true };
  }
  if (status === 409) return { error: 'taken', value: name };
  if (status === 404) return { error: 'not_found', value: name };
  return { error: 'unavailable', value: name };
}

/** Soft-deletes a gate. Returns an error code, or nothing when it worked. */
export async function deleteGate(
  contractId: string,
  gateId: string,
  locale: string,
): Promise<'has_actuator' | 'not_found' | 'unavailable' | undefined> {
  const api = (await actionApi()) ?? (await endSession(locale));
  const result = await api
    .DELETE('/cms/contracts/{contractId}/gates/{gateId}', {
      params: { path: { contractId, gateId } },
    })
    .catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (!result.response.ok) {
    // 409 GATE_HAS_ACTUATOR: a device is installed on it.
    if (status === 409) return 'has_actuator';
    return status === 404 ? 'not_found' : 'unavailable';
  }
  refresh();
  return undefined;
}
