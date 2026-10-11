'use client';

import { CheckIcon, ChevronsUpDownIcon, SearchIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { Popover } from 'radix-ui';
import { useEffect, useMemo, useState, type KeyboardEvent } from 'react';
import { Button } from '@/components/ui/button';
import { cn, normalize } from '@/lib/utils';

interface Zone {
  id: string;
  region: string;
  /** "Caracas", "Argentina / Buenos Aires". */
  city: string;
  /** "UTC−04:00" today (it changes with daylight saving time). */
  offset: string;
  /** What the search box matches against: id, city and offset. */
  haystack: string;
}

/** Every IANA time zone the browser knows, in region order ("America", "Europe"…). */
function allZones(): Zone[] {
  const now = new Date();
  return Intl.supportedValuesOf('timeZone').map((id) => {
    const [region = id, ...rest] = id.split('/');
    const offset =
      new Intl.DateTimeFormat('en', {
        timeZone: id,
        timeZoneName: 'longOffset',
      })
        .formatToParts(now)
        .find((part) => part.type === 'timeZoneName')
        ?.value.replace('GMT', 'UTC') ?? '';
    const city = (rest.length ? rest.join(' / ') : id).replaceAll('_', ' ');
    return {
      id,
      region,
      city,
      offset: offset.replace('-', '−'),
      // "utc-04", "-04" and "caracas" all find America/Caracas.
      haystack: normalize(`${id.replaceAll('_', ' ')} ${city} ${offset}`),
    };
  });
}

/** The browser's own zone, when it's one the list offers. */
export function browserTimeZone(fallback: string): string {
  const zone = Intl.DateTimeFormat().resolvedOptions().timeZone;
  return Intl.supportedValuesOf('timeZone').includes(zone) ? zone : fallback;
}

/**
 * Time zone picker: a dropdown of ~400 zones grouped by region, with a search box.
 * Submits its value under `name` like a native field.
 */
export function TimezoneSelect({
  id,
  name,
  defaultValue,
  invalid,
}: {
  id: string;
  name: string;
  defaultValue: string;
  invalid?: boolean;
}) {
  const t = useTranslations('contracts.form');
  const zones = useMemo(() => allZones(), []);
  // Controlled, so a failed submit (which resets the form) keeps the choice.
  const [value, setValue] = useState(defaultValue);
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [active, setActive] = useState(0);

  const needle = normalize(query.trim());
  const visible = needle
    ? zones.filter((zone) => zone.haystack.includes(needle))
    : zones;
  const selected = zones.find((zone) => zone.id === value);
  const listboxId = `${id}-listbox`;
  const optionId = (index: number) => `${id}-option-${index}`;

  // Keep the highlighted option in view while moving with the keyboard.
  const activeId = optionId(active);
  useEffect(() => {
    if (open) {
      document.getElementById(activeId)?.scrollIntoView({ block: 'nearest' });
    }
  }, [open, activeId]);

  const onOpenChange = (next: boolean) => {
    if (next) {
      // Start from the full list, on the current choice.
      setQuery('');
      setActive(
        Math.max(
          0,
          zones.findIndex((zone) => zone.id === value),
        ),
      );
    }
    setOpen(next);
  };

  const choose = (zone: Zone | undefined) => {
    if (!zone) return;
    setValue(zone.id);
    setOpen(false);
  };

  const onKeyDown = (event: KeyboardEvent) => {
    const last = visible.length - 1;
    const moves: Record<string, number> = {
      ArrowDown: Math.min(active + 1, last),
      ArrowUp: Math.max(active - 1, 0),
      Home: 0,
      End: last,
    };
    if (event.key in moves) {
      event.preventDefault();
      setActive(moves[event.key]!);
    } else if (event.key === 'Enter') {
      // Never submit the contract form from the search box.
      event.preventDefault();
      choose(visible[active]);
    }
  };

  return (
    <Popover.Root open={open} onOpenChange={onOpenChange}>
      <input type="hidden" name={name} value={value} />
      <Popover.Trigger asChild>
        <Button
          id={id}
          type="button"
          variant="outline"
          role="combobox"
          aria-expanded={open}
          aria-controls={listboxId}
          aria-invalid={invalid}
          className="aria-invalid:border-destructive w-full justify-between font-normal"
        >
          <span className="flex min-w-0 items-center gap-2">
            {/* The full id: "Caracas" alone could be any region's. */}
            <span className="truncate">
              {selected?.id.replaceAll('_', ' ') ?? value}
            </span>
            {selected && (
              <span className="text-muted-foreground text-xs tabular-nums">
                {selected.offset}
              </span>
            )}
          </span>
          <ChevronsUpDownIcon className="text-muted-foreground" />
        </Button>
      </Popover.Trigger>
      {/* Not portaled: it stays inside the dialog, whose scroll lock would block the list. */}
      <Popover.Content
        align="start"
        sideOffset={4}
        className="bg-popover text-popover-foreground ring-foreground/10 z-50 w-(--radix-popover-trigger-width) overflow-hidden rounded-lg shadow-md ring-1"
      >
        <div className="flex items-center gap-2 border-b px-3">
          <SearchIcon className="text-muted-foreground size-4 shrink-0" />
          <input
            value={query}
            onChange={(event) => {
              setQuery(event.target.value);
              setActive(0);
            }}
            onKeyDown={onKeyDown}
            placeholder={t('timezoneSearch')}
            aria-label={t('timezoneSearch')}
            aria-controls={listboxId}
            aria-activedescendant={visible.length ? activeId : undefined}
            autoComplete="off"
            className="placeholder:text-muted-foreground h-9 w-full bg-transparent text-sm outline-none"
          />
        </div>
        <div
          id={listboxId}
          role="listbox"
          className="max-h-64 overflow-y-auto p-1"
        >
          {visible.length === 0 && (
            <p className="text-muted-foreground py-6 text-center text-sm">
              {t('timezoneNoResults')}
            </p>
          )}
          {visible.map((zone, index) => (
            <div key={zone.id} role="presentation">
              {zone.region !== visible[index - 1]?.region && (
                <p
                  role="presentation"
                  className="text-muted-foreground px-2 pt-2 pb-1 text-xs"
                >
                  {zone.region}
                </p>
              )}
              <div
                id={optionId(index)}
                role="option"
                aria-selected={zone.id === value}
                onMouseMove={() => setActive(index)}
                onClick={() => choose(zone)}
                className={cn(
                  'flex cursor-default items-center gap-2 rounded-md px-2 py-1.5 text-sm',
                  index === active && 'bg-accent text-accent-foreground',
                )}
              >
                <span className="truncate">{zone.city}</span>
                <span className="text-muted-foreground text-xs tabular-nums">
                  {zone.offset}
                </span>
                {zone.id === value && <CheckIcon className="ml-auto size-4" />}
              </div>
            </div>
          ))}
        </div>
      </Popover.Content>
    </Popover.Root>
  );
}
