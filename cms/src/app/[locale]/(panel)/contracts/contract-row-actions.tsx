'use client';

import { PencilIcon, Trash2Icon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useState } from 'react';
import { RowActions } from '@/components/page/row-actions';
import type { components } from '@/lib/api/schema';
import { ContractFormDialog } from './contract-form-dialog';
import { DeleteContractDialog } from './delete-contract-dialog';

type Contract = components['schemas']['ContractResponseDto'];

/** The "⋯" menu of a row in the list: edit or delete without opening the contract. */
export function ContractRowActions({ contract }: { contract: Contract }) {
  const t = useTranslations('contracts');
  const [dialog, setDialog] = useState<'edit' | 'delete' | null>(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);

  return (
    <>
      <RowActions
        label={t('rowActions', { name: contract.name })}
        actions={[
          {
            label: t('detail.edit'),
            icon: PencilIcon,
            onSelect: () => setDialog('edit'),
          },
          {
            label: t('delete.button'),
            icon: Trash2Icon,
            onSelect: () => setDialog('delete'),
            destructive: true,
          },
        ]}
      />
      <ContractFormDialog
        contract={contract}
        open={dialog === 'edit'}
        onOpenChange={onOpenChange}
      />
      <DeleteContractDialog
        contractId={contract.id}
        name={contract.name}
        open={dialog === 'delete'}
        onOpenChange={onOpenChange}
      />
    </>
  );
}
