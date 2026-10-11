'use client';

import { Loader2Icon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useTransition } from 'react';
import { SearchableSelect } from '@/components/page/searchable-select';
import { useRouter } from '@/i18n/navigation';
import type { components } from '@/lib/api/schema';

type Contract = components['schemas']['ContractResponseDto'];

/**
 * Chooses the contract a section works on (its units, its devices). The choice lives in
 * the URL (?contract=…), so a reload or a shared link opens the same contract.
 */
export function ContractPicker({
  pathname,
  contracts,
  selectedId,
}: {
  pathname: '/units' | '/devices' | '/events';
  contracts: Contract[];
  selectedId: string | undefined;
}) {
  const t = useTranslations('contractPicker');
  const router = useRouter();
  const [pending, startTransition] = useTransition();

  return (
    <div className="flex w-full max-w-md items-center gap-2">
      <SearchableSelect
        id="section-contract"
        value={selectedId}
        onChange={(contract) =>
          startTransition(() =>
            router.replace({ pathname, query: { contract } }),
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
