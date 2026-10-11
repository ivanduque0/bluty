'use client';

import {
  DoorClosedIcon,
  PencilIcon,
  PlusIcon,
  SearchIcon,
  Trash2Icon,
} from 'lucide-react';
import { useFormatter, useTranslations } from 'next-intl';
import { useDeferredValue, useState } from 'react';
import { EmptyState } from '@/components/page/empty-state';
import { RowActions } from '@/components/page/row-actions';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { Link } from '@/i18n/navigation';
import type { components } from '@/lib/api/schema';
import { normalize } from '@/lib/utils';
import { DeleteUnitDialog, UnitFormDialog } from './unit-dialogs';

type Contract = components['schemas']['ContractResponseDto'];
type Unit = components['schemas']['UnitResponseDto'];

/** The units of one contract: search, create, rename and delete. */
export function UnitsList({
  contract,
  units,
}: {
  contract: Contract;
  units: Unit[];
}) {
  const t = useTranslations('units');
  const [query, setQuery] = useState('');
  const deferred = useDeferredValue(query);

  const newButton = (
    <UnitFormDialog
      contractId={contract.id}
      trigger={
        <Button>
          <PlusIcon />
          {t('new')}
        </Button>
      }
    />
  );

  if (units.length === 0) {
    return (
      <EmptyState
        icon={DoorClosedIcon}
        title={t('empty')}
        description={t('emptyDescription', { contract: contract.name })}
        action={newButton}
      />
    );
  }

  const needle = normalize(deferred.trim());
  const visible = needle
    ? units.filter((unit) => normalize(unit.label).includes(needle))
    : units;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="relative w-full max-w-sm">
          <SearchIcon className="text-muted-foreground pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2" />
          <Input
            type="search"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            placeholder={t('search')}
            aria-label={t('search')}
            className="pl-9"
          />
        </div>
        <div className="flex items-center gap-3">
          <p className="text-muted-foreground text-sm">
            {t('count', { count: visible.length })}
          </p>
          {newButton}
        </div>
      </div>

      <div className="bg-card overflow-hidden rounded-xl border shadow-xs">
        <Table>
          <TableHeader>
            <TableRow className="bg-muted/50 hover:bg-muted/50">
              <TableHead className="pl-4">{t('label')}</TableHead>
              <TableHead>{t('createdAt')}</TableHead>
              <TableHead className="w-12 pr-4">
                <span className="sr-only">{t('actions')}</span>
              </TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {visible.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={3}
                  className="text-muted-foreground h-24 text-center"
                >
                  {t('noResults', { query: deferred.trim() })}
                </TableCell>
              </TableRow>
            ) : (
              visible.map((unit) => (
                <UnitRow key={unit.id} unit={unit} contract={contract} />
              ))
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}

function UnitRow({ unit, contract }: { unit: Unit; contract: Contract }) {
  const t = useTranslations('units');
  const format = useFormatter();
  const [dialog, setDialog] = useState<'edit' | 'delete' | null>(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);

  return (
    // The label's link covers the whole row, so any part of it opens the unit.
    <TableRow className="relative cursor-pointer">
      <TableCell className="pl-4">
        <div className="flex items-center gap-3">
          <div className="bg-accent text-accent-foreground flex size-9 shrink-0 items-center justify-center rounded-lg">
            <DoorClosedIcon className="size-4" />
          </div>
          <Link
            href={`/units/${contract.id}/${unit.id}`}
            className="focus-visible:after:ring-ring block truncate font-medium after:absolute after:inset-0 focus-visible:outline-none focus-visible:after:ring-2 focus-visible:after:ring-inset"
          >
            {unit.label}
          </Link>
        </div>
      </TableCell>
      <TableCell className="text-muted-foreground">
        {/* In the building's own time zone. */}
        {format.dateTime(new Date(unit.createdAt), {
          dateStyle: 'medium',
          timeZone: contract.timezone,
        })}
      </TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { label: unit.label })}
          actions={[
            {
              label: t('rename'),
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
        <UnitFormDialog
          contractId={contract.id}
          unit={unit}
          open={dialog === 'edit'}
          onOpenChange={onOpenChange}
        />
        <DeleteUnitDialog
          unit={unit}
          open={dialog === 'delete'}
          onOpenChange={onOpenChange}
        />
      </TableCell>
    </TableRow>
  );
}
