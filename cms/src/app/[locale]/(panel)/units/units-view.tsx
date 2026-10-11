import { Building2Icon, MousePointerClickIcon } from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { ContractPicker } from '@/components/page/contract-picker';
import { EmptyState } from '@/components/page/empty-state';
import { Button } from '@/components/ui/button';
import { Link } from '@/i18n/navigation';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { UnitsList } from './units-list';

/** The contract picker and, once one is chosen, its units. Reads the session: render inside <Suspense>. */
export async function UnitsView({ contractId }: { contractId?: string }) {
  const api = await serverApi();
  const [t, contracts] = await Promise.all([
    getTranslations('units'),
    api.GET('/cms/contracts').then(unwrap),
  ]);

  if (contracts.length === 0) {
    return (
      <EmptyState
        icon={Building2Icon}
        title={t('noContracts')}
        description={t('noContractsDescription')}
        action={
          <Button asChild>
            <Link href="/contracts">{t('goToContracts')}</Link>
          </Button>
        }
      />
    );
  }

  // With a single contract there is nothing to choose. An unknown id chooses nothing.
  const contract =
    contracts.find((c) => c.id === contractId) ??
    (contracts.length === 1 ? contracts[0] : undefined);
  const units = contract
    ? await api
        .GET('/cms/contracts/{contractId}/units', {
          params: { path: { contractId: contract.id } },
        })
        .then(unwrap)
    : [];

  return (
    <div className="space-y-6">
      <ContractPicker
        pathname="/units"
        contracts={contracts}
        selectedId={contract?.id}
      />
      {contract ? (
        // Keyed: switching contracts starts with an empty search.
        <UnitsList key={contract.id} contract={contract} units={units} />
      ) : (
        <EmptyState
          icon={MousePointerClickIcon}
          title={t('pickContract')}
          description={t('pickContractDescription')}
        />
      )}
    </div>
  );
}
