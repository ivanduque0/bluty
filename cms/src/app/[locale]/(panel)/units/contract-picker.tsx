'use client';

import { Loader2Icon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useTransition } from 'react';
import { SearchableSelect } from '@/components/page/searchable-select';
import { useRouter } from '@/i18n/navigation';
import type { components } from '@/lib/api/schema';

type Contract = components['schemas']['ContractResponseDto'];

/**
 * Chooses whose units to show. The choice lives in the URL (?contract=…), so a reload
 * or a shared link opens the same contract.
 */
export function ContractPicker({
  contracts,
  selectedId,
}: {
  contracts: Contract[];
  selectedId: string | undefined;
}) {
  const t = useTranslations('units.picker');
  const router = useRouter();
  const [pending, startTransition] = useTransition();

  return (
    <div className="flex w-full max-w-md items-center gap-2">
      <SearchableSelect
        id="units-contract"
        value={selectedId}
        onChange={(contract) =>
          startTransition(() =>
            router.replace({ pathname: '/units', query: { contract } }),
          )
        }
        options={contracts.map((contract) => ({
          value: contract.id,
          label: contract.name,
          hint: contract.address ?? undefined,
        }))}
        placeholder={t('placeholder')}
        searchPlaceholder={t('search')}
        emptyText={t('noResults')}
        disabled={pending}
        className="h-9"
      />
      {pending && (
        <Loader2Icon className="text-muted-foreground size-4 shrink-0 animate-spin" />
      )}
    </div>
  );
}
