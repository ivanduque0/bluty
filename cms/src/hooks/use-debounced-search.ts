'use client';

import { useEffect, useRef, useState } from 'react';

/** Wait this long after the last keystroke before searching. */
export const SEARCH_DEBOUNCE_MS = 400;

/**
 * A search box that updates as you type but searches once you stop. `onSearch` gets the
 * trimmed term, or undefined below `minLength` (one letter would match half the list),
 * and only when that differs from `current`, the search in effect.
 */
export function useDebouncedSearch({
  current,
  minLength,
  onSearch,
}: {
  current: string | undefined;
  minLength: number;
  onSearch: (term: string | undefined) => void;
}) {
  const [value, setValue] = useState(current ?? '');
  const timer = useRef<ReturnType<typeof setTimeout>>(undefined);
  useEffect(() => () => clearTimeout(timer.current), []);

  const change = (next: string) => {
    setValue(next);
    clearTimeout(timer.current);
    timer.current = setTimeout(() => {
      const term = next.trim();
      const search = term.length >= minLength ? term : undefined;
      if (search !== current) onSearch(search);
    }, SEARCH_DEBOUNCE_MS);
  };

  /** Empties the box and drops a search still waiting to run. */
  const clear = () => {
    clearTimeout(timer.current);
    setValue('');
  };

  return { value, change, clear };
}
