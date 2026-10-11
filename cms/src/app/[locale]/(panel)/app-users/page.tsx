import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { AppUsersList } from './app-users-list';
import { hasFilters, parseFilters, type AppUserFilters } from './search';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('appUsers');
  return { title: t('title') };
}

/** The people who use the app, across every building; ?q= and ?contract= narrow it. */
export default async function AppUsersPage({
  searchParams,
}: PageProps<'/[locale]/app-users'>) {
  const t = await getTranslations('appUsers');

  return (
    <>
      <PageHeader title={t('title')} description={t('description')} />
      <Suspense fallback={<TableSkeleton rows={8} />}>
        {searchParams.then((params) => (
          <AppUsersResults filters={parseFilters(params)} />
        ))}
      </Suspense>
    </>
  );
}

/** Loads the first page and the contracts to filter by. Reads the session: render inside <Suspense>. */
async function AppUsersResults({ filters }: { filters: AppUserFilters }) {
  const api = await serverApi();
  const [firstPage, contracts] = await Promise.all([
    // Nothing asked, nothing to fetch: the list starts empty (the API agrees).
    hasFilters(filters)
      ? api
          .GET('/cms/app-users', {
            params: {
              query: { search: filters.search, contractId: filters.contractId },
            },
          })
          .then(unwrap)
      : { items: [], nextCursor: null },
    api.GET('/cms/contracts').then(unwrap),
  ]);
  return (
    <AppUsersList
      filters={filters}
      contracts={contracts.map(({ id, name }) => ({ id, name }))}
      firstPage={firstPage}
    />
  );
}
