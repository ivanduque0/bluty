'use server';

import { actionApi, endSession } from '@/lib/api/action-api';
import type { components } from '@/lib/api/schema';
import type { AppUserFilters } from './search';

export type AppUserPage = components['schemas']['AppUserMembershipPageDto'];

/** The next page of app users, for "Load more". */
export async function loadMoreAppUsers(
  { search, contractId }: AppUserFilters,
  cursor: string,
  locale: string,
): Promise<
  { page: AppUserPage; error?: undefined } | { error: 'unavailable' }
> {
  const api = (await actionApi()) ?? (await endSession(locale));
  const result = await api
    .GET('/cms/app-users', {
      params: { query: { search, contractId, cursor } },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  return result.data ? { page: result.data } : { error: 'unavailable' };
}
