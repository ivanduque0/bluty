'use server';

import { actionApi, endSession } from '@/lib/api/action-api';
import type { components } from '@/lib/api/schema';
import { toApiQuery, type EventFilters } from './filters';

export type EventPage = components['schemas']['EventPageDto'];

/** The next page of the access log, for "Load more". */
export async function loadMoreEvents(
  contract: { id: string; timezone: string },
  filters: EventFilters,
  cursor: string,
  locale: string,
): Promise<{ page: EventPage; error?: undefined } | { error: 'unavailable' }> {
  const api = (await actionApi()) ?? (await endSession(locale));
  const result = await api
    .GET('/cms/contracts/{contractId}/events', {
      params: {
        path: { contractId: contract.id },
        query: toApiQuery(filters, contract.timezone, cursor),
      },
    })
    .catch(() => null);
  if (!result) return { error: 'unavailable' };
  if (result.response.status === 401) return endSession(locale);
  return result.data ? { page: result.data } : { error: 'unavailable' };
}
