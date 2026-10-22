'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';

type Result = { data?: unknown; error?: unknown; response: Response };

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

const errorCode = (result: Result) =>
  (result.error as { code?: string } | undefined)?.code;

const ipv4 = z.ipv4();
const field = (form: FormData, name: string) => String(form.get(name) ?? '');

/* ---------- Controllers ---------- */

const controllerSchema = z.object({
  name: z.string().trim().min(2).max(60),
  description: z.string().trim().max(500),
  ipAddress: ipv4,
  connectivity: z.enum(['online', 'ble_only']),
});

type ControllerField = keyof typeof controllerSchema.shape;

export type ControllerFormState = {
  saved?: boolean;
  /** Only when a controller is created: shown once, then it can only be rotated. */
  secret?: string;
  error?: 'not_found' | 'unavailable';
  /** Fields that failed validation, here or on the API (a taken name or IP). */
  invalid?: ControllerField[];
  taken?: ('name' | 'ipAddress')[];
};

/** Registers a controller (no `controllerId` in the form) or edits one. */
export async function saveController(
  _previous: ControllerFormState,
  form: FormData,
): Promise<ControllerFormState> {
  const locale = field(form, 'locale') || routing.defaultLocale;
  const contractId = field(form, 'contractId');
  const controllerId = field(form, 'controllerId') || undefined;
  const parsed = controllerSchema.safeParse({
    name: field(form, 'name'),
    description: field(form, 'description'),
    ipAddress: field(form, 'ipAddress').trim(),
    connectivity: field(form, 'connectivity'),
  });
  if (!parsed.success) {
    return {
      invalid: [
        ...new Set(parsed.error.issues.map((issue) => issue.path[0])),
      ] as ControllerField[],
    };
  }
  const body = { ...parsed.data, description: parsed.data.description || null };

  const api = await withApi(locale);
  const result = await (
    controllerId
      ? api.PATCH('/cms/contracts/{contractId}/controllers/{controllerId}', {
          params: { path: { contractId, controllerId } },
          body,
        })
      : api.POST('/cms/contracts/{contractId}/controllers', {
          params: { path: { contractId } },
          body,
        })
  ).catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    const secret = (result.data as { secret?: string } | undefined)?.secret;
    return secret ? { saved: true, secret } : { saved: true };
  }
  return deviceFormError(result);
}

/** Taken names and IPs go under their field; anything else above the form. */
function deviceFormError(result: Result) {
  switch (errorCode(result)) {
    case 'CONTROLLER_NAME_TAKEN':
      return { taken: ['name' as const] };
    case 'IP_ADDRESS_TAKEN':
      return { taken: ['ipAddress' as const] };
  }
  return {
    error:
      result.response.status === 404
        ? ('not_found' as const)
        : ('unavailable' as const),
  };
}

type ControllerIds = { contractId: string; controllerId: string };
type LinkIds = ControllerIds & { actuatorId: string };
type Failure = 'not_found' | 'unavailable';

/** Maps a call that returns nothing useful: an error code, or undefined when it worked. */
async function settle(
  locale: string,
  request: Promise<Result>,
): Promise<Failure | undefined> {
  const result = await request.catch(() => null);
  if (!result) return 'unavailable';
  if (result.response.status === 401) return endSession(locale);
  if (!result.response.ok) {
    return result.response.status === 404 ? 'not_found' : 'unavailable';
  }
  refresh();
  return undefined;
}

/** A new secret for the controller; the old one stops working once it's provisioned. */
export async function rotateSecret(
  ids: ControllerIds,
  locale: string,
): Promise<{ secret: string; error?: undefined } | { error: Failure }> {
  const api = await withApi(locale);
  const result = await api
    .POST(
      '/cms/contracts/{contractId}/controllers/{controllerId}/rotate-secret',
      { params: { path: ids } },
    )
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.data) return { secret: result.data.secret };
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

export type Provisioning = {
  controllerId: string;
  secret: string;
  gateIds: string[];
};

export type ProvisioningFailure =
  'wrong_password' | 'rate_limited' | 'not_found' | 'unavailable';

/**
 * The controller's current secret and gates, to provision its board without rotating the
 * secret (ADR-0013). Asks for the user's password; changes nothing.
 */
export async function getProvisioning(
  ids: ControllerIds,
  currentPassword: string,
  locale: string,
): Promise<
  { data: Provisioning; error?: undefined } | { error: ProvisioningFailure }
> {
  const api = await withApi(locale);
  const result = await api
    .POST(
      '/cms/contracts/{contractId}/controllers/{controllerId}/provisioning',
      { params: { path: ids }, body: { currentPassword } },
    )
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.data) return { data: result.data };
  if (errorCode(result) === 'WRONG_CURRENT_PASSWORD') {
    return { error: 'wrong_password' };
  }
  if (result.response.status === 429) return { error: 'rate_limited' };
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

export async function deleteController(
  ids: ControllerIds,
  locale: string,
): Promise<Failure | undefined> {
  const api = await withApi(locale);
  return settle(
    locale,
    api.DELETE('/cms/contracts/{contractId}/controllers/{controllerId}', {
      params: { path: ids },
    }),
  );
}

/* ---------- Links between a controller and actuators ---------- */

export type KeyResult =
  | { localKey: string; error?: undefined }
  | { error: Failure | 'already_linked' };

/** Lets the controller drive the actuator. Returns the pair's key, shown only now. */
export async function linkActuator(
  ids: LinkIds,
  locale: string,
): Promise<KeyResult> {
  const api = await withApi(locale);
  const result = await api
    .POST(
      '/cms/contracts/{contractId}/controllers/{controllerId}/actuators/{actuatorId}',
      { params: { path: ids } },
    )
    .catch(() => null);
  return keyResult(locale, result);
}

/** A new key for the pair, e.g. after replacing one of the devices. */
export async function rotateLinkKey(
  ids: LinkIds,
  locale: string,
): Promise<KeyResult> {
  const api = await withApi(locale);
  const result = await api
    .POST(
      '/cms/contracts/{contractId}/controllers/{controllerId}/actuators/{actuatorId}/rotate-key',
      { params: { path: ids } },
    )
    .catch(() => null);
  return keyResult(locale, result);
}

async function keyResult(
  locale: string,
  result: (Result & { data?: { localKey: string } }) | null,
): Promise<KeyResult> {
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.data) {
    refresh();
    return { localKey: result.data.localKey };
  }
  // Linked meanwhile: its key can't be read again, only rotated.
  if (errorCode(result) === 'DEVICE_LINK_EXISTS') {
    refresh();
    return { error: 'already_linked' };
  }
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

export async function unlinkActuator(
  ids: LinkIds,
  locale: string,
): Promise<Failure | undefined> {
  const api = await withApi(locale);
  return settle(
    locale,
    api.DELETE(
      '/cms/contracts/{contractId}/controllers/{controllerId}/actuators/{actuatorId}',
      { params: { path: ids } },
    ),
  );
}

/* ---------- Actuators ---------- */

export type ActuatorFormState = {
  saved?: boolean;
  error?: 'not_found' | 'unavailable';
  invalid?: ('gateId' | 'ipAddress')[];
  taken?: ('gateId' | 'ipAddress')[];
};

/** Installs an actuator on a gate (no `actuatorId` in the form) or changes its IP. */
export async function saveActuator(
  _previous: ActuatorFormState,
  form: FormData,
): Promise<ActuatorFormState> {
  const locale = field(form, 'locale') || routing.defaultLocale;
  const contractId = field(form, 'contractId');
  const actuatorId = field(form, 'actuatorId') || undefined;
  const ipAddress = field(form, 'ipAddress').trim();
  const gateId = field(form, 'gateId');

  const invalid: ActuatorFormState['invalid'] = [];
  if (!ipv4.safeParse(ipAddress).success) invalid.push('ipAddress');
  if (!actuatorId && !z.uuid().safeParse(gateId).success)
    invalid.push('gateId');
  if (invalid.length) return { invalid };

  const api = await withApi(locale);
  const result = await (
    actuatorId
      ? api.PATCH('/cms/contracts/{contractId}/actuators/{actuatorId}', {
          params: { path: { contractId, actuatorId } },
          body: { ipAddress },
        })
      : api.POST('/cms/contracts/{contractId}/actuators', {
          params: { path: { contractId } },
          body: { gateId, ipAddress },
        })
  ).catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  switch (errorCode(result)) {
    case 'IP_ADDRESS_TAKEN':
      return { taken: ['ipAddress'] };
    case 'GATE_ALREADY_HAS_ACTUATOR':
      return { taken: ['gateId'] };
  }
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

/** Deletes an actuator and its links; its gate can then be deleted. */
export async function deleteActuator(
  ids: { contractId: string; actuatorId: string },
  locale: string,
): Promise<Failure | undefined> {
  const api = await withApi(locale);
  return settle(
    locale,
    api.DELETE('/cms/contracts/{contractId}/actuators/{actuatorId}', {
      params: { path: ids },
    }),
  );
}
