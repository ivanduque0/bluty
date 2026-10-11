'use client';

import { Building2Icon, MapPinIcon, PlusIcon, SearchIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useDeferredValue, useState } from 'react';
import { EmptyState } from '@/components/page/empty-state';
import { Badge } from '@/components/ui/badge';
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
import { ContractFormDialog } from './contract-form-dialog';
import { ContractRowActions } from './contract-row-actions';

type Contract = components['schemas']['ContractResponseDto'];

export function ContractsList({ contracts }: { contracts: Contract[] }) {
  const t = useTranslations('contracts');
  const [query, setQuery] = useState('');
  const deferred = useDeferredValue(query);

  if (contracts.length === 0) {
    return (
      <EmptyState
        icon={Building2Icon}
        title={t('empty')}
        description={t('emptyDescription')}
        action={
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
    );
  }

  const needle = normalize(deferred.trim());
  const visible = needle
    ? contracts.filter((c) =>
        normalize(`${c.name} ${c.address ?? ''}`).includes(needle),
      )
    : contracts;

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
        <p className="text-muted-foreground text-sm">
          {t('count', { count: visible.length })}
        </p>
      </div>

      <div className="bg-card overflow-hidden rounded-xl border shadow-xs">
        <Table>
          <TableHeader>
            <TableRow className="bg-muted/50 hover:bg-muted/50">
              <TableHead className="pl-4">{t('name')}</TableHead>
              <TableHead>{t('timezone')}</TableHead>
              <TableHead>{t('limits')}</TableHead>
              <TableHead className="w-12 pr-4">
                <span className="sr-only">{t('actions')}</span>
              </TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {visible.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={4}
                  className="text-muted-foreground h-24 text-center"
                >
                  {t('noResults', { query: deferred.trim() })}
                </TableCell>
              </TableRow>
            ) : (
              visible.map((contract) => (
                // The name's link covers the whole row, so any part of it opens the contract.
                <TableRow key={contract.id} className="relative cursor-pointer">
                  <TableCell className="pl-4">
                    <div className="flex items-center gap-3">
                      <div className="bg-accent text-accent-foreground flex size-9 shrink-0 items-center justify-center rounded-lg">
                        <Building2Icon className="size-4" />
                      </div>
                      <div className="min-w-0">
                        <Link
                          href={`/contracts/${contract.id}`}
                          className="block truncate font-medium after:absolute after:inset-0 focus-visible:outline-none focus-visible:after:ring-2 focus-visible:after:ring-ring focus-visible:after:ring-inset"
                        >
                          {contract.name}
                        </Link>
                        <p className="text-muted-foreground flex items-center gap-1 truncate text-xs">
                          <MapPinIcon className="size-3 shrink-0" />
                          {contract.address ?? t('noAddress')}
                        </p>
                      </div>
                    </div>
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {contract.timezone}
                  </TableCell>
                  <TableCell>
                    <div className="flex flex-wrap gap-1.5">
                      <Badge variant="secondary">
                        {t('roles.primary', {
                          count: contract.maxPrimaryPerUnit,
                        })}
                      </Badge>
                      <Badge variant="secondary">
                        {t('roles.secondary', {
                          count: contract.maxSecondaryPerUnit,
                        })}
                      </Badge>
                      <Badge variant="secondary">
                        {t('roles.employee', {
                          count: contract.maxEmployeePerUnit,
                        })}
                      </Badge>
                    </div>
                  </TableCell>
                  <TableCell className="pr-4 text-right">
                    <ContractRowActions contract={contract} />
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
