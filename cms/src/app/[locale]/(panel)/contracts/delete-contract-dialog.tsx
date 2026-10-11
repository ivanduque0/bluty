'use client';

import { Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState, useTransition, type ReactNode } from 'react';
import { toast } from 'sonner';
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from '@/components/ui/alert-dialog';
import { useRouter } from '@/i18n/navigation';
import { deleteContract } from './actions';

/**
 * Asks for confirmation and soft-deletes the contract. From the detail page
 * (`backToList`) it then goes to the list; from the list it just reloads it.
 * Opens from its `trigger`, or from outside through `open`/`onOpenChange`.
 */
export function DeleteContractDialog({
  contractId,
  name,
  backToList,
  trigger,
  open: openProp,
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
  const [pending, startTransition] = useTransition();
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;

  const confirm = (event: React.MouseEvent) => {
    // Keep the dialog open (and its spinner visible) until the API answers.
    event.preventDefault();
    startTransition(async () => {
      const error = await deleteContract(contractId, locale);
      if (error) {
        toast.error(t(error));
        return;
      }
      toast.success(t('done', { name }));
      setOpen(false);
      if (backToList) router.push('/contracts');
      else router.refresh();
    });
  };

  return (
    <AlertDialog open={open} onOpenChange={(next) => !pending && setOpen(next)}>
      {trigger && <AlertDialogTrigger asChild>{trigger}</AlertDialogTrigger>}
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{t('title', { name })}</AlertDialogTitle>
          <AlertDialogDescription>{t('description')}</AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={pending}>
            {t('cancel')}
          </AlertDialogCancel>
          <AlertDialogAction
            variant="destructive"
            onClick={confirm}
            disabled={pending}
          >
            {pending && <Loader2Icon className="animate-spin" />}
            {pending ? t('deleting') : t('confirm')}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
