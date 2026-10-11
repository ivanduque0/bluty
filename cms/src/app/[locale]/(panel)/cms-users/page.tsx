import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { currentUser } from '@/lib/auth/current-user';
import { UsersList } from './users-list';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('cmsUsers');
  return { title: t('title') };
}

export default async function UsersPage() {
  const t = await getTranslations('cmsUsers');

  return (
    <>
      <PageHeader title={t('title')} description={t('description')} />
      <Suspense fallback={<TableSkeleton />}>
        <UsersTable />
      </Suspense>
    </>
  );
}

/** Loads the accounts and who is looking. Reads the session: render inside <Suspense>. */
async function UsersTable() {
  const api = await serverApi();
  const [users, me] = await Promise.all([
    api.GET('/cms/users').then(unwrap),
    currentUser(),
  ]);
  return (
    <UsersList
      users={users}
      currentUserId={me.id}
      canManage={me.role === 'super_admin'}
    />
  );
}
