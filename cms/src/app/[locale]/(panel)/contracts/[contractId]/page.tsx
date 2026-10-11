import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { Skeleton } from '@/components/ui/skeleton';
import { ContractDetail } from './contract-detail';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('contracts');
  return { title: t('title') };
}

/** The id is only known at request time, so the whole contract streams in. */
export default function ContractPage({
  params,
}: PageProps<'/[locale]/contracts/[contractId]'>) {
  return (
    <Suspense fallback={<DetailSkeleton />}>
      {params.then(({ contractId }) => (
        <ContractDetail contractId={contractId} />
      ))}
    </Suspense>
  );
}

function DetailSkeleton() {
  return (
    <div className="space-y-8">
      <div className="space-y-3">
        <Skeleton className="h-4 w-48" />
        <Skeleton className="h-9 w-72" />
        <Skeleton className="h-4 w-56" />
      </div>
      <div className="grid gap-4 lg:grid-cols-2">
        <Skeleton className="h-48 w-full rounded-xl" />
        <Skeleton className="h-48 w-full rounded-xl" />
      </div>
    </div>
  );
}
