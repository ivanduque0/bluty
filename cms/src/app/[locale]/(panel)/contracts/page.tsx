import { PlusIcon } from 'lucide-react';
import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import { TableSkeleton } from '@/components/page/table-skeleton';
import { Button } from '@/components/ui/button';
import { ContractFormDialog } from './contract-form-dialog';
import { ContractsTable } from './contracts-table';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('contracts');
  return { title: t('title') };
}

export default async function ContractsPage() {
  const t = await getTranslations('contracts');

  return (
    <>
      <PageHeader
        title={t('title')}
        description={t('description')}
        actions={
          <ContractFormDialog
            trigger={
              <Button>
                <PlusIcon />
                {t('new')}
              </Button>
            }
          />
        }
      />
      <Suspense fallback={<TableSkeleton />}>
        <ContractsTable />
      </Suspense>
    </>
  );
}
