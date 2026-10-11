'use client';

import { EllipsisIcon, PencilIcon, Trash2Icon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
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
      {/* Not modal: a modal menu would fight the dialog it opens for focus. */}
      <DropdownMenu modal={false}>
        <DropdownMenuTrigger asChild>
          {/* Above the row's link, which covers the whole row. */}
          <Button
            variant="ghost"
            size="icon-sm"
            className="relative z-10"
            aria-label={t('rowActions', { name: contract.name })}
          >
            <EllipsisIcon />
          </Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end">
          <DropdownMenuItem onSelect={() => setDialog('edit')}>
            <PencilIcon />
            {t('detail.edit')}
          </DropdownMenuItem>
          <DropdownMenuSeparator />
          <DropdownMenuItem
            variant="destructive"
            onSelect={() => setDialog('delete')}
          >
            <Trash2Icon />
            {t('delete.button')}
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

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
