'use server';

import { routing } from '@/i18n/routing';
import { refresh } from 'next/cache';
import { z } from 'zod';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { components } from '@/lib/api/schema';
import type { Api } from '@/lib/api/server-api';

type Result = { data?: unknown; error?: unknown; response: Response };

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

const errorCode = (result: Result) =>
  (result.error as { code?: string } | undefined)?.code;

const ipv4 = z.ipv4();
const field = (form: FormData, name: string) => String(form.get(name) ?? '');

/**
 * The device network chosen in the form: `undefined` when the form has no such field
 * (nothing to change), `null` for "no network", `false` when it isn't an id.
 */
function networkField(form: FormData): string | null | undefined | false {
  if (!form.has('networkId')) return undefined;
  const value = field(form, 'networkId');
  if (value === '') return null;
  return z.uuid().safeParse(value).success ? value : false;
}

/** Errors about the device's network: under the IP (outside it) or the network field. */
type NetworkFormError = { outside?: true; network?: 'not_found' | 'linked' };

function networkFormError(result: Result): NetworkFormError | undefined {
  switch (errorCode(result)) {
    case 'IP_OUTSIDE_NETWORK':
      return { outside: true };
    case 'NETWORK_NOT_FOUND':
      return { network: 'not_found' };
    case 'DEVICE_LINKED_IN_NETWORK':
      return { network: 'linked' };
  }
  return undefined;
}

/* ---------- Controllers ---------- */

const controllerSchema = z.object({
  name: z.string().trim().min(2).max(60),
  description: z.string().trim().max(500),
  ipAddress: ipv4,
  connectivity: z.enum(['online', 'ble_only']),
});

type ControllerField = keyof typeof controllerSchema.shape | 'networkId';

export type ControllerFormState = NetworkFormError & {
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
  const networkId = networkField(form);
  if (!parsed.success || networkId === false) {
    const invalid = parsed.success
      ? []
      : (parsed.error.issues.map(
          (issue) => issue.path[0],
        ) as ControllerField[]);
    if (networkId === false) invalid.push('networkId');
    return { invalid: [...new Set(invalid)] };
  }
  const body = {
    ...parsed.data,
    description: parsed.data.description || null,
    ...(networkId !== undefined && { networkId }),
  };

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
function deviceFormError(result: Result): ControllerFormState {
  const network = networkFormError(result);
  if (network) return network;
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

export type Provisioning = components['schemas']['ProvisioningDto'];
export type ActuatorProvisioning =
  components['schemas']['ActuatorProvisioningDto'];

export type ProvisioningFailure =
  | 'wrong_password'
  | 'rate_limited'
  | 'without_network'
  | 'not_found'
  | 'unavailable';

/** What a call guarded by the user's password answers: its data, or why not. */
export type Guarded<T> =
  { data: T; error?: undefined } | { error: ProvisioningFailure };

/** Maps a call that needs the user's password (ADR-0013); changes nothing, so no refresh. */
async function guarded<T>(
  locale: string,
  request: Promise<Result & { data?: T }>,
): Promise<Guarded<T>> {
  const result = await request.catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.data) return { data: result.data };
  switch (errorCode(result)) {
    case 'WRONG_CURRENT_PASSWORD':
      return { error: 'wrong_password' };
    case 'DEVICE_WITHOUT_NETWORK':
      return { error: 'without_network' };
  }
  if (result.response.status === 429) return { error: 'rate_limited' };
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

/**
 * The controller's current secret, gates, network and pair keys, to provision its board
 * without rotating anything (ADR-0013, ADR-0014). Asks for the user's password.
 */
export async function getProvisioning(
  ids: ControllerIds,
  currentPassword: string,
  locale: string,
): Promise<Guarded<Provisioning>> {
  const api = await withApi(locale);
  return guarded(
    locale,
    api.POST(
      '/cms/contracts/{contractId}/controllers/{controllerId}/provisioning',
      { params: { path: ids }, body: { currentPassword } },
    ),
  );
}

/** The actuator's IP, network and pair keys, to provision its board (ADR-0014). */
export async function getActuatorProvisioning(
  ids: { contractId: string; actuatorId: string },
  currentPassword: string,
  locale: string,
): Promise<Guarded<ActuatorProvisioning>> {
  const api = await withApi(locale);
  return guarded(
    locale,
    api.POST(
      '/cms/contracts/{contractId}/actuators/{actuatorId}/provisioning',
      { params: { path: ids }, body: { currentPassword } },
    ),
  );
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
  | {
      error:
        Failure | 'already_linked' | 'different_network' | 'without_network';
    };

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
  // Links only join devices on one network (ADR-0014).
  if (errorCode(result) === 'DIFFERENT_NETWORK') {
    return { error: 'different_network' };
  }
  if (errorCode(result) === 'DEVICE_WITHOUT_NETWORK') {
    return { error: 'without_network' };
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

export type ActuatorFormState = NetworkFormError & {
  saved?: boolean;
  error?: 'not_found' | 'unavailable';
  invalid?: ('gateId' | 'ipAddress' | 'networkId')[];
  taken?: ('gateId' | 'ipAddress')[];
};

/** Installs an actuator on a gate (no `actuatorId` in the form) or changes its IP and network. */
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
  const networkId = networkField(form);
  if (networkId === false) invalid.push('networkId');
  if (invalid.length || networkId === false) return { invalid };
  const network = networkId !== undefined ? { networkId } : {};

  const api = await withApi(locale);
  const result = await (
    actuatorId
      ? api.PATCH('/cms/contracts/{contractId}/actuators/{actuatorId}', {
          params: { path: { contractId, actuatorId } },
          body: { ipAddress, ...network },
        })
      : api.POST('/cms/contracts/{contractId}/actuators', {
          params: { path: { contractId } },
          body: { gateId, ipAddress, ...network },
        })
  ).catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  const networkError = networkFormError(result);
  if (networkError) return networkError;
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

/* ---------- Device networks (ADR-0014) ---------- */

/** Printable ASCII, 8–63 characters: a WPA2 passphrase, as the API checks it. */
const wifiPassword = z.string().regex(/^[\x20-\x7E]{8,63}$/);

/** 1–32 bytes in UTF-8 (802.11 counts bytes) and no control characters, as the API checks it. */
const ssid = z.string().refine((value) => {
  const bytes = new TextEncoder().encode(value).length;
  // eslint-disable-next-line no-control-regex
  return bytes >= 1 && bytes <= 32 && !/[\u0000-\u001f\u007f]/.test(value);
});

const networkSchema = z.object({
  name: z.string().trim().min(2).max(60),
  ssid,
  password: wifiPassword.optional(),
  netmask: ipv4,
  gateway: ipv4,
});

type NetworkField = keyof typeof networkSchema.shape;

export type NetworkFormState = {
  saved?: boolean;
  error?: 'not_found' | 'unavailable';
  invalid?: NetworkField[];
  /** Another network of the contract has that name. */
  taken?: true;
  /** The new netmask or gateway would leave some of its devices' IPs outside it. */
  devicesOutside?: true;
};

/**
 * Adds a network (no `networkId` in the form) or edits one. Editing with an empty
 * password keeps the current one.
 */
export async function saveNetwork(
  _previous: NetworkFormState,
  form: FormData,
): Promise<NetworkFormState> {
  const locale = field(form, 'locale') || routing.defaultLocale;
  const contractId = field(form, 'contractId');
  const networkId = field(form, 'networkId') || undefined;
  const password = field(form, 'password');
  const parsed = networkSchema.safeParse({
    name: field(form, 'name'),
    ssid: field(form, 'ssid'),
    password: password === '' && networkId ? undefined : password,
    netmask: field(form, 'netmask').trim(),
    gateway: field(form, 'gateway').trim(),
  });
  if (!parsed.success) {
    return {
      invalid: [
        ...new Set(parsed.error.issues.map((issue) => issue.path[0])),
      ] as NetworkField[],
    };
  }
  const { password: newPassword, ...rest } = parsed.data;

  const api = await withApi(locale);
  const result = await (
    networkId
      ? api.PATCH('/cms/contracts/{contractId}/device-networks/{networkId}', {
          params: { path: { contractId, networkId } },
          body: newPassword ? { ...rest, password: newPassword } : rest,
        })
      : api.POST('/cms/contracts/{contractId}/device-networks', {
          params: { path: { contractId } },
          body: { ...rest, password: newPassword ?? '' },
        })
  ).catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  if (result.response.ok) {
    refresh();
    return { saved: true };
  }
  switch (errorCode(result)) {
    case 'NETWORK_NAME_TAKEN':
      return { taken: true };
    case 'INVALID_NETMASK':
      return { invalid: ['netmask'] };
    case 'INVALID_GATEWAY':
      return { invalid: ['gateway'] };
    case 'DEVICE_IP_OUTSIDE_NETWORK':
      return { devicesOutside: true };
  }
  return {
    error: result.response.status === 404 ? 'not_found' : 'unavailable',
  };
}

type NetworkIds = { contractId: string; networkId: string };

/** Deletes a network no device is anchored to. */
export async function deleteNetwork(
  ids: NetworkIds,
  locale: string,
): Promise<Failure | 'in_use' | undefined> {
  const api = await withApi(locale);
  const result = await api
    .DELETE('/cms/contracts/{contractId}/device-networks/{networkId}', {
      params: { path: ids },
    })
    .catch(() => null);
  if (!result) return 'unavailable';
  if (errorCode(result) === 'NETWORK_IN_USE') return 'in_use';
  return settle(locale, Promise.resolve(result));
}

/** The network's Wi-Fi password, with the user's own password (ADR-0014). */
export async function getNetworkPassword(
  ids: NetworkIds,
  currentPassword: string,
  locale: string,
): Promise<Guarded<{ password: string }>> {
  const api = await withApi(locale);
  return guarded(
    locale,
    api.POST(
      '/cms/contracts/{contractId}/device-networks/{networkId}/password',
      { params: { path: ids }, body: { currentPassword } },
    ),
  );
}
