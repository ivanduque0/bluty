import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { Skeleton } from '@/components/ui/skeleton';
import { UnitDetail } from './unit-detail';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('units');
  return { title: t('title') };
}

/** The ids are only known at request time, so the whole unit streams in. */
export default function UnitPage({
  params,
}: PageProps<'/[locale]/units/[contractId]/[unitId]'>) {
  return (
    <Suspense fallback={<DetailSkeleton />}>
      {params.then(({ contractId, unitId }) => (
        <UnitDetail contractId={contractId} unitId={unitId} />
      ))}
    </Suspense>
  );
}

function DetailSkeleton() {
  return (
    <div className="space-y-8">
      <div className="space-y-3">
        <Skeleton className="h-4 w-64" />
        <Skeleton className="h-9 w-48" />
        <Skeleton className="h-4 w-40" />
      </div>
      <Skeleton className="h-64 w-full rounded-xl" />
    </div>
  );
}
