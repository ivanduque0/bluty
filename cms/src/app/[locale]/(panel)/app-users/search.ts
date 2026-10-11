/** The API's bounds for a search. */
export const SEARCH_MIN = 2;
export const SEARCH_MAX = 60;

/** The search in the URL (?q=…), or undefined when missing or out of bounds. */
export function parseSearch(value: string | string[] | undefined) {
  const search = typeof value === 'string' ? value.trim() : '';
  return search.length >= SEARCH_MIN && search.length <= SEARCH_MAX
    ? search
    : undefined;
}

/** The filters in the URL: ?q= (name or phone) and ?contract= (an id). */
export interface AppUserFilters {
  search?: string;
  contractId?: string;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Drops anything malformed instead of failing. */
export function parseFilters(
  params: Record<string, string | string[] | undefined>,
): AppUserFilters {
  const contract = params.contract;
  return {
    search: parseSearch(params.q),
    contractId:
      typeof contract === 'string' && UUID.test(contract)
        ? contract
        : undefined,
  };
}

/** The filters back as URL params, leaving out the empty ones. */
export function toQuery({ search, contractId }: AppUserFilters) {
  return {
    ...(search && { q: search }),
    ...(contractId && { contract: contractId }),
  };
}

/** Whether anything narrows the list; without it, nothing is listed. */
export const hasFilters = ({ search, contractId }: AppUserFilters) =>
  !!search || !!contractId;
