'use client';

import { useLocale, useTranslations } from 'next-intl';
import type { ReactNode } from 'react';
import { useRouter } from '@/i18n/navigation';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { NameFormDialog } from '@/components/page/name-form-dialog';
import type { components } from '@/lib/api/schema';
import { deleteUnit, saveUnit } from './actions';

type Unit = components['schemas']['UnitResponseDto'];

/** New unit in a contract (no `unit`) or rename one. */
export function UnitFormDialog({
  contractId,
  unit,
  trigger,
  open,
  onOpenChange,
}: {
  contractId: string;
  unit?: Unit;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  return (
    <NameFormDialog
      namespace="units.form"
      action={saveUnit}
      hidden={unit ? { contractId, unitId: unit.id } : { contractId }}
      current={unit?.label}
      maxLength={60}
      trigger={trigger}
      open={open}
      onOpenChange={onOpenChange}
    />
  );
}

/**
 * Asks for confirmation and soft-deletes the unit. From the unit's own page
 * (`backToList`) it then goes to the contract's units.
 */
export function DeleteUnitDialog({
  unit,
  backToList,
  trigger,
  open,
  onOpenChange,
}: {
  unit: Unit;
  backToList?: boolean;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('units.delete');
  const locale = useLocale();
  const router = useRouter();

  return (
    <ConfirmDialog
      title={t('title', { label: unit.label })}
      description={t('description')}
      confirmLabel={t('confirm')}
      pendingLabel={t('deleting')}
      cancelLabel={t('cancel')}
      trigger={trigger}
      open={open}
      onOpenChange={onOpenChange}
      onConfirm={async () => {
        const error = await deleteUnit(unit.contractId, unit.id, locale);
        if (error) {
          toast.error(t(error));
          return false;
        }
        toast.success(t('done', { label: unit.label }));
        if (backToList) {
          router.push({
            pathname: '/units',
            query: { contract: unit.contractId },
          });
        } else {
          router.refresh();
        }
        return true;
      }}
    />
  );
}
