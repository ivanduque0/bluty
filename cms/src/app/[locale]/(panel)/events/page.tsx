import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { Skeleton } from '@/components/ui/skeleton';
import { EventsView } from './events-view';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('events');
  return { title: t('title') };
}

/** The access log of the contract in ?contract=…, narrowed by the other params. */
export default async function EventsPage({
  searchParams,
}: PageProps<'/[locale]/events'>) {
  const t = await getTranslations('events');

  return (
    <>
      <PageHeader title={t('title')} description={t('description')} />
      <Suspense
        fallback={
          <div className="space-y-6">
            <Skeleton className="h-9 w-full max-w-md" />
            <TableSkeleton rows={8} />
          </div>
        }
      >
        {searchParams.then((params) => (
          <EventsView params={params} />
        ))}
      </Suspense>
    </>
  );
}
