import { ArrowLeftIcon, Building2Icon } from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { EmptyState } from '@/components/page/empty-state';
import { Button } from '@/components/ui/button';
import { Link } from '@/i18n/navigation';

/** A contract id that doesn't exist, or a contract that was deleted. */
export default async function ContractNotFound() {
  const t = await getTranslations('contracts.detail');

  return (
    <EmptyState
      icon={Building2Icon}
      title={t('notFoundTitle')}
      description={t('notFoundDescription')}
      action={
        <Button variant="outline" asChild>
          <Link href="/contracts">
            <ArrowLeftIcon />
            {t('back')}
          </Link>
        </Button>
      }
    />
  );
}
