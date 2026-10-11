import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { Skeleton } from '@/components/ui/skeleton';
import { UnitsView } from './units-view';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('units');
  return { title: t('title') };
}

/** Units of the contract chosen in ?contract=…; the header prerenders, the rest streams. */
export default async function UnitsPage({
  searchParams,
}: PageProps<'/[locale]/units'>) {
  const t = await getTranslations('units');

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
          <UnitsView
            contractId={typeof contract === 'string' ? contract : undefined}
          />
        ))}
      </Suspense>
    </>
  );
}
