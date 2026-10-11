import { ArrowLeftIcon, DoorClosedIcon } from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { EmptyState } from '@/components/page/empty-state';
import { Button } from '@/components/ui/button';
import { Link } from '@/i18n/navigation';

/** A unit (or contract) that doesn't exist, or was deleted. */
export default async function UnitNotFound() {
  const t = await getTranslations('units');

  return (
    <EmptyState
      icon={DoorClosedIcon}
      title={t('notFoundTitle')}
      description={t('notFoundDescription')}
      action={
        <Button variant="outline" asChild>
          <Link href="/units">
            <ArrowLeftIcon />
            {t('back')}
          </Link>
        </Button>
      }
    />
  );
}
