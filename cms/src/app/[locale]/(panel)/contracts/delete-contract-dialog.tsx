'use client';

import { useLocale, useTranslations } from 'next-intl';
import type { ReactNode } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { useRouter } from '@/i18n/navigation';
import { deleteContract } from './actions';

/**
 * Asks for confirmation and soft-deletes the contract. From the detail page
 * (`backToList`) it then goes to the list; from the list it just reloads it.
 */
export function DeleteContractDialog({
  contractId,
  name,
  backToList,
  trigger,
  open,
  onOpenChange,
}: {
  contractId: string;
  name: string;
  backToList?: boolean;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('contracts.delete');
  const locale = useLocale();
  const router = useRouter();

  return (
    <ConfirmDialog
      title={t('title', { name })}
      description={t('description')}
      confirmLabel={t('confirm')}
      pendingLabel={t('deleting')}
      cancelLabel={t('cancel')}
      trigger={trigger}
      open={open}
      onOpenChange={onOpenChange}
      onConfirm={async () => {
        const error = await deleteContract(contractId, locale);
        if (error) {
          toast.error(t(error));
          return false;
        }
        toast.success(t('done', { name }));
        if (backToList) router.push('/contracts');
        else router.refresh();
        return true;
      }}
    />
  );
}
