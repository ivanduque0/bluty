import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { Skeleton } from '@/components/ui/skeleton';
import { DevicesView } from './devices-view';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('devices');
  return { title: t('title') };
}

/** Devices of the contract chosen in ?contract=…; the header prerenders, the rest streams. */
export default async function DevicesPage({
  searchParams,
}: PageProps<'/[locale]/devices'>) {
  const t = await getTranslations('devices');

  return (
    <>
      <PageHeader title={t('title')} description={t('description')} />
      <Suspense
        fallback={
          <div className="space-y-6">
            <Skeleton className="h-9 w-full max-w-md" />
            <TableSkeleton />
          </div>
        }
      >
        {searchParams.then(({ contract }) => (
          <DevicesView
            contractId={typeof contract === 'string' ? contract : undefined}
          />
        ))}
      </Suspense>
    </>
  );
}
