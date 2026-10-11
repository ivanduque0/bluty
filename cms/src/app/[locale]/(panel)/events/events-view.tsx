import { Building2Icon, MousePointerClickIcon } from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { ContractPicker } from '@/components/page/contract-picker';
import { EmptyState } from '@/components/page/empty-state';
import { Button } from '@/components/ui/button';
import { Link } from '@/i18n/navigation';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { EventsFilters } from './events-filters';
import { EventsTable } from './events-table';
import { parseFilters, toApiQuery } from './filters';

/** The contract picker and, once one is chosen, its access log. Reads the session: render inside <Suspense>. */
export async function EventsView({
  params,
}: {
  params: Record<string, string | string[] | undefined>;
}) {
  const api = await serverApi();
  const [t, contracts] = await Promise.all([
    getTranslations('events'),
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
    contracts.find((c) => c.id === params.contract) ??
    (contracts.length === 1 ? contracts[0] : undefined);

  return (
    <div className="space-y-6">
      <ContractPicker
        pathname="/events"
        contracts={contracts}
        selectedId={contract?.id}
      />
      {contract ? (
        <ContractEvents contract={contract} filters={parseFilters(params)} />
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

async function ContractEvents({
  contract,
  filters,
}: {
  contract: { id: string; timezone: string };
  filters: ReturnType<typeof parseFilters>;
}) {
  const api = await serverApi();
  const path = { contractId: contract.id };
  const [firstPage, gates, units] = await Promise.all([
    api
      .GET('/cms/contracts/{contractId}/events', {
        params: { path, query: toApiQuery(filters, contract.timezone) },
      })
      .then(unwrap),
    api
      .GET('/cms/contracts/{contractId}/gates', { params: { path } })
      .then(unwrap),
    api
      .GET('/cms/contracts/{contractId}/units', { params: { path } })
      .then(unwrap),
  ]);
  // Keyed by the filters: a new search starts again from its first page.
  const key = JSON.stringify(filters);

  return (
    <div className="space-y-4">
      <EventsFilters
        contractId={contract.id}
        filters={filters}
        gates={gates}
        units={units}
      />
      <EventsTable
        key={key}
        contract={contract}
        filters={filters}
        firstPage={firstPage}
      />
    </div>
  );
}
