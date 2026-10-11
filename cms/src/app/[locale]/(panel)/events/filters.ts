import { z } from 'zod';
import { dayRange, isDay } from '@/lib/zoned-date';

export const RESULTS = ['granted', 'denied', 'failed'] as const;
export type AccessResult = (typeof RESULTS)[number];

/** What the access log is narrowed to. Lives in the URL, so it can be shared or reloaded. */
export interface EventFilters {
  result?: AccessResult;
  gateId?: string;
  unitId?: string;
  /** Whole days in the contract's time zone, "YYYY-MM-DD", both inclusive. */
  fromDay?: string;
  toDay?: string;
  /** Name or phone of the person, or part of it (the API matches both). */
  search?: string;
}

/** The URL's names for each filter. */
export const PARAMS = {
  result: 'result',
  gateId: 'gate',
  unitId: 'unit',
  fromDay: 'from',
  toDay: 'to',
  search: 'q',
} as const satisfies Record<keyof EventFilters, string>;

export const PAGE_SIZE = 50;

/** The API's bounds for a search. */
export const SEARCH_MIN = 2;
export const SEARCH_MAX = 60;

const uuid = z.uuid();

/** Reads the filters from the URL, dropping anything malformed instead of failing. */
export function parseFilters(
  params: Record<string, string | string[] | undefined>,
): EventFilters {
  const get = (name: string) => {
    const value = params[name];
    return typeof value === 'string' ? value : undefined;
  };
  const id = (name: string) => {
    const value = get(name);
    return value && uuid.safeParse(value).success ? value : undefined;
  };
  const result = get(PARAMS.result);
  const fromDay = get(PARAMS.fromDay);
  const toDay = get(PARAMS.toDay);
  const search = get(PARAMS.search)?.trim();
  return {
    result: RESULTS.includes(result as AccessResult)
      ? (result as AccessResult)
      : undefined,
    gateId: id(PARAMS.gateId),
    unitId: id(PARAMS.unitId),
    fromDay: isDay(fromDay) ? fromDay : undefined,
    toDay: isDay(toDay) ? toDay : undefined,
    search:
      search && search.length >= SEARCH_MIN && search.length <= SEARCH_MAX
        ? search
        : undefined,
  };
}

/** The filters as the API's query, with the days turned into instants in `timeZone`. */
export function toApiQuery(
  filters: EventFilters,
  timeZone: string,
  cursor?: string,
) {
  const { from, to } = dayRange(timeZone, filters.fromDay, filters.toDay);
  return {
    result: filters.result,
    gateId: filters.gateId,
    unitId: filters.unitId,
    from,
    to,
    search: filters.search,
    cursor,
    limit: PAGE_SIZE,
  };
}

export const hasFilters = (filters: EventFilters) =>
  Object.values(filters).some((value) => value !== undefined);
