'use client';

import { useTranslations } from 'next-intl';
import { SearchableSelect } from '@/components/page/searchable-select';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldLabel,
} from '@/components/ui/field';

export interface NetworkOption {
  id: string;
  name: string;
}

export type NetworkFieldError = 'not_found' | 'linked' | 'invalid';

/**
 * The device network a controller or actuator is anchored to (ADR-0014), submitted as
 * `networkId`: empty for "no network".
 */
export function NetworkField({
  id,
  networks,
  value,
  onChange,
  error,
}: {
  id: string;
  networks: NetworkOption[];
  /** The chosen network's id, or '' for none. */
  value: string;
  onChange: (value: string) => void;
  error?: NetworkFieldError;
}) {
  const t = useTranslations('devices.networkField');

  return (
    <Field data-invalid={!!error}>
      <FieldLabel htmlFor={id}>{t('network')}</FieldLabel>
      <SearchableSelect
        id={id}
        name="networkId"
        value={value}
        onChange={onChange}
        options={[
          { value: '', label: t('none') },
          ...networks.map((network) => ({
            value: network.id,
            label: network.name,
          })),
        ]}
        placeholder={t('networkPlaceholder')}
        searchPlaceholder={t('networkSearch')}
        emptyText={t('networkNoResults')}
        invalid={!!error}
      />
      {error ? (
        <FieldError>{t(`networkErrors.${error}`)}</FieldError>
      ) : (
        <FieldDescription>{t('networkHint')}</FieldDescription>
      )}
    </Field>
  );
}

/** Which error the network field shows for a form's state. */
export function networkError(state: {
  network?: 'not_found' | 'linked';
  invalid?: string[];
}): NetworkFieldError | undefined {
  if (state.network) return state.network;
  return state.invalid?.includes('networkId') ? 'invalid' : undefined;
}
