'use client';

import { useTranslations } from 'next-intl';
import { useMemo, useState } from 'react';
import {
  SearchableSelect,
  type SelectOption,
} from '@/components/page/searchable-select';

/** Every IANA time zone the browser knows, grouped by region ("America", "Europe"…). */
function timeZoneOptions(): SelectOption[] {
  const now = new Date();
  return Intl.supportedValuesOf('timeZone').map((id) => {
    const [region = id, ...rest] = id.split('/');
    // "UTC-04:00" today (it changes with daylight saving time).
    const offset =
      new Intl.DateTimeFormat('en', {
        timeZone: id,
        timeZoneName: 'longOffset',
      })
        .formatToParts(now)
        .find((part) => part.type === 'timeZoneName')
        ?.value.replace('GMT', 'UTC') ?? '';
    return {
      value: id,
      // "Caracas", "Argentina / Buenos Aires".
      label: (rest.length ? rest.join(' / ') : id).replaceAll('_', ' '),
      hint: offset.replace('-', '−'),
      group: region,
      // "utc-04" and "-04" find it too.
      keywords: `${id.replaceAll('_', ' ')} ${offset}`,
    };
  });
}

/** The browser's own zone, when it's one the list offers. */
export function browserTimeZone(fallback: string): string {
  const zone = Intl.DateTimeFormat().resolvedOptions().timeZone;
  return Intl.supportedValuesOf('timeZone').includes(zone) ? zone : fallback;
}

/** Time zone picker for the contract form; submits its value under `name`. */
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
  const options = useMemo(() => timeZoneOptions(), []);
  // Controlled, so a failed submit (which resets the form) keeps the choice.
  const [value, setValue] = useState(defaultValue);

  return (
    <SearchableSelect
      id={id}
      name={name}
      value={value}
      onChange={setValue}
      options={options}
      invalid={invalid}
      searchPlaceholder={t('timezoneSearch')}
      emptyText={t('timezoneNoResults')}
      // The full id: "Caracas" alone could be any region's.
      renderValue={(option) => (
        <>
          <span className="truncate">{option.value.replaceAll('_', ' ')}</span>
          <span className="text-muted-foreground text-xs tabular-nums">
            {option.hint}
          </span>
        </>
      )}
    />
  );
}
