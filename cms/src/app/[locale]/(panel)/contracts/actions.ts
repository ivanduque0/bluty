'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';

const limit = z.coerce.number().int().min(0).max(100);

const contractSchema = z.object({
  name: z.string().trim().min(2).max(120),
  address: z.string().trim().max(200),
  timezone: z
    .string()
    .trim()
    .min(1)
    .max(64)
    .refine((zone) => Intl.supportedValuesOf('timeZone').includes(zone)),
  maxPrimaryPerUnit: limit,
  maxSecondaryPerUnit: limit,
  maxEmployeePerUnit: limit,
});

type ContractField = keyof typeof contractSchema.shape;

export type ContractFormState = {
  /** Set once the contract was saved. */
  savedId?: string;
  error?: 'not_found' | 'unavailable';
  /** Fields that failed validation, here or on the API. */
  invalid?: ContractField[];
  /** What the user typed, so a failed submit doesn't wipe the form. */
  values?: Record<string, string>;
};

/** Field names as submitted, plus the hidden locale and contract id. */
function readForm(form: FormData) {
  const values = Object.fromEntries(
    [...form.entries()].map(([key, value]) => [key, String(value)]),
  );
  return {
    values,
    locale: values.locale ?? routing.defaultLocale,
    contractId: values.id,
  };
}

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

/** Maps the API's answer to the form state; a 401 ends the session. */
async function fromResponse(
  locale: string,
  values: Record<string, string>,
  result: { data?: { id: string }; error?: unknown; response: Response },
): Promise<ContractFormState> {
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  if (result.data) return { savedId: result.data.id };
  const code = (result.error as { code?: string } | undefined)?.code;
  if (code === 'INVALID_TIME_ZONE') return { invalid: ['timezone'], values };
  if (status === 404) return { error: 'not_found', values };
  return { error: 'unavailable', values };
}

function validate(values: Record<string, string>) {
  const parsed = contractSchema.safeParse(values);
  if (parsed.success) return { data: parsed.data };
  const invalid = [
    ...new Set(parsed.error.issues.map((issue) => issue.path[0])),
  ] as ContractField[];
  return { invalid };
}

export async function createContract(
  _previous: ContractFormState,
  form: FormData,
): Promise<ContractFormState> {
  const { values, locale } = readForm(form);
  const { data, invalid } = validate(values);
  if (!data) return { invalid, values };

  const api = await withApi(locale);
  const result = await api
    .POST('/cms/contracts', {
      body: { ...data, address: data.address || undefined },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable', values };
  return fromResponse(locale, values, result);
}

export async function updateContract(
  _previous: ContractFormState,
  form: FormData,
): Promise<ContractFormState> {
  const { values, locale, contractId } = readForm(form);
  const { data, invalid } = validate(values);
  if (!data) return { invalid, values };

  const api = await withApi(locale);
  const result = await api
    .PATCH('/cms/contracts/{contractId}', {
      params: { path: { contractId: contractId ?? '' } },
      body: { ...data, address: data.address || null },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable', values };
  const state = await fromResponse(locale, values, result);
  // The detail page shows the new data without a navigation.
  if (state.savedId) refresh();
  return state;
}

/** Soft-deletes a contract. Returns an error code, or nothing when it worked. */
export async function deleteContract(
  contractId: string,
  locale: string,
): Promise<'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const result = await api
    .DELETE('/cms/contracts/{contractId}', {
      params: { path: { contractId } },
    })
    .catch(() => null);
  if (!result) return 'unavailable';
  if (result.response.status === 401) return endSession(locale);
  if (result.response.ok) return undefined;
  return result.response.status === 404 ? 'not_found' : 'unavailable';
}
