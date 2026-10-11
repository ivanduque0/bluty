'use server';

import { refresh } from 'next/cache';
import { actionApi, endSession } from '@/lib/api/action-api';
import type { Api } from '@/lib/api/server-api';
import type {
  EffectiveAccess,
  RestrictionsAtLevel,
  RestrictionTarget,
  Scope,
} from './rows';

/** Where the restriction lives: a contract, one of its units, or a member of one. */
export type RestrictionLevel =
  | { scope: 'contract'; contractId: string }
  | { scope: 'unit'; contractId: string; unitId: string }
  | {
      scope: 'membership';
      contractId: string;
      unitId: string;
      membershipId: string;
    };

const PREFIX: Record<Scope, string> = {
  contract: '/cms/contracts/{contractId}',
  unit: '/cms/contracts/{contractId}/units/{unitId}',
  membership:
    '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
};

/**
 * The route of one restriction. The three levels share the same routes under
 * different prefixes, which the typed client can't express as one call.
 */
function route(level: RestrictionLevel, target: RestrictionTarget) {
  const { scope, ...ids } = level;
  const path =
    target.kind === 'gate'
      ? `${PREFIX[scope]}/restrictions/gates/{gateId}`
      : `${PREFIX[scope]}/restrictions/services/{service}`;
  const params =
    target.kind === 'gate'
      ? { ...ids, gateId: target.gateId }
      : { ...ids, service: target.service };
  return { path, params: { params: { path: params } } };
}

async function withApi(locale: string): Promise<Api> {
  return (await actionApi()) ?? endSession(locale);
}

/**
 * Restricts (or lifts) a service or gate at one level. Returns an error code, or nothing
 * when it worked. Both directions are idempotent: lifting a restriction someone else
 * already lifted counts as done.
 */
export async function setRestriction(
  level: RestrictionLevel,
  target: RestrictionTarget,
  restricted: boolean,
  locale: string,
): Promise<'not_found' | 'unavailable' | undefined> {
  const api = await withApi(locale);
  const { path, params } = route(level, target);
  // Each route is typed on its own in the API client; the three-level shape is checked
  // by the tests instead.
  const request: Promise<{ error?: unknown; response: Response }> = restricted
    ? api.PUT(path as never, params as never)
    : api.DELETE(path as never, params as never);
  const result = await request.catch(() => null);
  if (!result) return 'unavailable';
  const { status } = result.response;
  if (status === 401) return endSession(locale);
  const alreadyLifted =
    !restricted &&
    (result.error as { code?: string } | undefined)?.code ===
      'RESTRICTION_NOT_FOUND';
  if (result.response.ok || alreadyLifted) {
    refresh();
    return undefined;
  }
  // The contract, unit, member or gate is gone.
  return status === 404 ? 'not_found' : 'unavailable';
}

export type MemberRestrictions =
  | {
      gates: { id: string; name: string }[];
      here: RestrictionsAtLevel;
      access: EffectiveAccess;
      error?: undefined;
    }
  | { error: 'not_found' | 'unavailable' };

/** A member's own restrictions and effective access, for their dialog. */
export async function loadMemberRestrictions(
  ids: { contractId: string; unitId: string; membershipId: string },
  locale: string,
): Promise<MemberRestrictions> {
  const api = await withApi(locale);
  const member = { params: { path: ids } };
  const results = await Promise.all([
    api.GET('/cms/contracts/{contractId}/gates', {
      params: { path: { contractId: ids.contractId } },
    }),
    api.GET(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions',
      member,
    ),
    api.GET(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}/access',
      member,
    ),
  ]).catch(() => null);
  if (!results) return { error: 'unavailable' };
  const [gates, here, access] = results;
  const statuses = results.map((result) => result.response.status);
  if (statuses.includes(401)) return endSession(locale);
  if (gates.data && here.data && access.data) {
    return { gates: gates.data, here: here.data, access: access.data };
  }
  return { error: statuses.includes(404) ? 'not_found' : 'unavailable' };
}
