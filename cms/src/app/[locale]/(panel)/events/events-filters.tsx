'use client';

import { Loader2Icon, SearchIcon, XIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useTransition } from 'react';
import { SearchableSelect } from '@/components/page/searchable-select';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { useDebouncedSearch } from '@/hooks/use-debounced-search';
import { useRouter } from '@/i18n/navigation';
import { cn } from '@/lib/utils';
import {
  DIRECTIONS,
  hasFilters,
  PARAMS,
  RESULTS,
  SEARCH_MAX,
  SEARCH_MIN,
  type EventFilters as Filters,
} from './filters';

const ALL = '';

/**
 * Narrows the access log. Every change goes to the URL (replacing, not adding to the
 * history), and the server loads the matching first page.
 */
export function EventsFilters({
  contractId,
  filters,
  gates,
  units,
}: {
  contractId: string;
  filters: Filters;
  gates: { id: string; name: string }[];
  units: { id: string; label: string }[];
}) {
  const t = useTranslations('events.filters');
  const router = useRouter();
  const [pending, startTransition] = useTransition();

  const apply = (next: Filters) => {
    const query: Record<string, string> = { contract: contractId };
    for (const [key, name] of Object.entries(PARAMS)) {
      const value = next[key as keyof Filters];
      if (value) query[name] = value;
    }
    startTransition(() => router.replace({ pathname: '/events', query }));
  };
  const set = <K extends keyof Filters>(key: K, value: Filters[K] | '') =>
    apply({ ...filters, [key]: value || undefined });

  const search = useDebouncedSearch({
    current: filters.search,
    minLength: SEARCH_MIN,
    onSearch: (term) => set('search', term ?? ''),
  });
  const clear = () => {
    search.clear();
    apply({});
  };

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-end gap-3">
        <div className="w-full max-w-xs space-y-1.5">
          <Label htmlFor="events-search">{t('search')}</Label>
          <div className="relative">
            <SearchIcon className="text-muted-foreground pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2" />
            <Input
              id="events-search"
              type="search"
              value={search.value}
              onChange={(event) => search.change(event.target.value)}
              placeholder={t('searchPlaceholder')}
              maxLength={SEARCH_MAX}
              autoComplete="off"
              className="pl-9"
            />
          </div>
        </div>
        <Segmented
          label={t('result')}
          options={RESULTS}
          value={filters.result}
          onChange={(result) => set('result', result ?? '')}
          optionLabel={(result) => t(`results.${result ?? 'all'}`)}
        />
        <Segmented
          label={t('direction')}
          options={DIRECTIONS}
          value={filters.direction}
          onChange={(direction) => set('direction', direction ?? '')}
          optionLabel={(direction) => t(`directions.${direction ?? 'all'}`)}
        />
        <div className="w-48 space-y-1.5">
          <Label htmlFor="events-gate">{t('gate')}</Label>
          <SearchableSelect
            id="events-gate"
            value={filters.gateId ?? ALL}
            onChange={(value) => set('gateId', value)}
            options={[
              { value: ALL, label: t('allGates') },
              ...gates.map((gate) => ({ value: gate.id, label: gate.name })),
            ]}
            searchPlaceholder={t('searchGate')}
            emptyText={t('noMatches')}
            className="h-8"
          />
        </div>
        <div className="w-48 space-y-1.5">
          <Label htmlFor="events-unit">{t('unit')}</Label>
          <SearchableSelect
            id="events-unit"
            value={filters.unitId ?? ALL}
            onChange={(value) => set('unitId', value)}
            options={[
              { value: ALL, label: t('allUnits') },
              ...units.map((unit) => ({ value: unit.id, label: unit.label })),
            ]}
            searchPlaceholder={t('searchUnit')}
            emptyText={t('noMatches')}
            className="h-8"
          />
        </div>
        <div className="space-y-1.5">
          <Label htmlFor="events-from">{t('from')}</Label>
          <Input
            id="events-from"
            type="date"
            value={filters.fromDay ?? ''}
            max={filters.toDay}
            onChange={(event) => set('fromDay', event.target.value)}
            className="w-40"
          />
        </div>
        <div className="space-y-1.5">
          <Label htmlFor="events-to">{t('to')}</Label>
          <Input
            id="events-to"
            type="date"
            value={filters.toDay ?? ''}
            min={filters.fromDay}
            onChange={(event) => set('toDay', event.target.value)}
            className="w-40"
          />
        </div>
        {hasFilters(filters) && (
          <Button type="button" variant="ghost" size="sm" onClick={clear}>
            <XIcon />
            {t('clear')}
          </Button>
        )}
        {pending && (
          <Loader2Icon className="text-muted-foreground mb-2 size-4 animate-spin" />
        )}
      </div>
    </div>
  );
}

/** One choice out of a few, plus "all" (undefined), as a row of radio buttons. */
function Segmented<T extends string>({
  label,
  options,
  value,
  onChange,
  optionLabel,
}: {
  label: string;
  options: readonly T[];
  value: T | undefined;
  onChange: (value: T | undefined) => void;
  optionLabel: (value: T | undefined) => string;
}) {
  return (
    <div className="space-y-1.5">
      <Label>{label}</Label>
      <div
        role="radiogroup"
        aria-label={label}
        className="bg-muted inline-flex rounded-lg p-0.5"
      >
        {[undefined, ...options].map((option) => (
          <button
            key={option ?? 'all'}
            type="button"
            role="radio"
            aria-checked={value === option}
            onClick={() => onChange(option)}
            className={cn(
              'rounded-md px-3 py-1 text-sm transition-colors',
              value === option
                ? 'bg-background shadow-xs'
                : 'text-muted-foreground hover:text-foreground',
            )}
          >
            {optionLabel(option)}
          </button>
        ))}
      </div>
    </div>
  );
}
