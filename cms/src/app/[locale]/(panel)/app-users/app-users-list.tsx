'use client';

import {
  Loader2Icon,
  SearchIcon,
  SmartphoneIcon,
  UsersIcon,
} from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState, useTransition } from 'react';
import { toast } from 'sonner';
import { RowActions } from '@/components/page/row-actions';
import { SearchableSelect } from '@/components/page/searchable-select';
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
import { useDebouncedSearch } from '@/hooks/use-debounced-search';
import { Link, useRouter } from '@/i18n/navigation';
import { loadMoreAppUsers, type AppUserPage } from './actions';
import { AppDeviceDialog } from './app-device-dialog';
import { loadUserDevices } from './device-actions';
import {
  hasFilters,
  SEARCH_MAX,
  SEARCH_MIN,
  toQuery,
  type AppUserFilters,
} from './search';

/** One membership: a person in two units is two rows. */
type Row = AppUserPage['items'][number];

/**
 * App users across every building, one row per membership (a person in two units shows
 * twice, each with its contract and unit). Search by name or phone and narrow to a
 * contract, in the URL so it can be shared. "Load more" follows the API's cursor.
 */
export function AppUsersList({
  filters,
  contracts,
  firstPage,
}: {
  filters: AppUserFilters;
  contracts: { id: string; name: string }[];
  firstPage: AppUserPage;
}) {
  const t = useTranslations('appUsers');
  const router = useRouter();
  const [searching, startSearch] = useTransition();

  const apply = (next: AppUserFilters) =>
    startSearch(() =>
      router.replace({ pathname: '/app-users', query: toQuery(next) }),
    );
  const search = useDebouncedSearch({
    current: filters.search,
    minLength: SEARCH_MIN,
    onSearch: (term) => apply({ ...filters, search: term }),
  });

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-3">
        <div className="relative w-full max-w-sm">
          <SearchIcon className="text-muted-foreground pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2" />
          <Input
            type="search"
            value={search.value}
            onChange={(event) => search.change(event.target.value)}
            placeholder={t('search')}
            aria-label={t('search')}
            maxLength={SEARCH_MAX}
            autoComplete="off"
            className="pl-9"
          />
        </div>
        <SearchableSelect
          id="app-users-contract"
          value={filters.contractId ?? ''}
          onChange={(contractId) =>
            apply({ ...filters, contractId: contractId || undefined })
          }
          options={[
            { value: '', label: t('allContracts') },
            ...contracts.map((contract) => ({
              value: contract.id,
              label: contract.name,
            })),
          ]}
          searchPlaceholder={t('searchContract')}
          emptyText={t('noContractMatches')}
          className="h-9 w-64"
        />
        {searching && (
          <Loader2Icon className="text-muted-foreground size-4 animate-spin" />
        )}
      </div>

      {/* Only the results start over with each search: the box above keeps its focus. */}
      <AppUsersResults
        key={JSON.stringify(filters)}
        filters={filters}
        firstPage={firstPage}
      />
    </div>
  );
}

/** The rows for the current filters, with "Load more". */
function AppUsersResults({
  filters,
  firstPage,
}: {
  filters: AppUserFilters;
  firstPage: AppUserPage;
}) {
  const t = useTranslations('appUsers');
  const locale = useLocale();
  const [loading, startLoad] = useTransition();
  const [items, setItems] = useState(firstPage.items);
  const [cursor, setCursor] = useState(firstPage.nextCursor);
  const current = filters.search;

  const loadMore = () =>
    startLoad(async () => {
      if (!cursor) return;
      const result = await loadMoreAppUsers(filters, cursor, locale);
      if (result.error) {
        toast.error(t('loadFailed'));
        return;
      }
      setItems((shown) => [...shown, ...result.page.items]);
      setCursor(result.page.nextCursor);
    });

  return (
    <>
      {!hasFilters(filters) ? (
        <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-xl border border-dashed py-14 text-center text-sm">
          <SearchIcon className="size-5" />
          <p className="text-foreground font-medium">{t('start')}</p>
          <p className="max-w-sm">{t('startDescription')}</p>
        </div>
      ) : items.length === 0 ? (
        <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-xl border border-dashed py-14 text-center text-sm">
          <UsersIcon className="size-5" />
          <p className="text-foreground font-medium">
            {current ? t('noResults', { query: current }) : t('noneInContract')}
          </p>
        </div>
      ) : (
        <>
          <div className="bg-card overflow-x-auto rounded-xl border shadow-xs">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('name')}</TableHead>
                  <TableHead>{t('phone')}</TableHead>
                  <TableHead>{t('contract')}</TableHead>
                  <TableHead>{t('unit')}</TableHead>
                  <TableHead>{t('role')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {items.map((row) => (
                  <AppUserRow key={row.membershipId} row={row} />
                ))}
              </TableBody>
            </Table>
          </div>
          <div className="flex items-center justify-between gap-3">
            <p className="text-muted-foreground text-sm">
              {t('shown', { count: items.length })}
            </p>
            {cursor && (
              <Button variant="outline" onClick={loadMore} disabled={loading}>
                {loading && <Loader2Icon className="animate-spin" />}
                {loading ? t('loading') : t('loadMore')}
              </Button>
            )}
          </div>
        </>
      )}
    </>
  );
}

function AppUserRow({ row }: { row: Row }) {
  const t = useTranslations('appUsers');
  const tRoles = useTranslations('members.roles');
  const locale = useLocale();
  const [devices, setDevices] = useState<ReturnType<
    typeof loadUserDevices
  > | null>(null);

  return (
    <TableRow>
      <TableCell className="pl-4">
        <p className="font-medium">{row.fullName}</p>
        {row.email && (
          <p className="text-muted-foreground text-xs">{row.email}</p>
        )}
      </TableCell>
      <TableCell className="tabular-nums">{row.phone}</TableCell>
      <TableCell>{row.contractName}</TableCell>
      <TableCell>
        <Link
          href={`/units/${row.contractId}/${row.unitId}`}
          className="font-medium underline-offset-4 hover:underline"
        >
          {row.unitLabel}
        </Link>
      </TableCell>
      <TableCell>
        <Badge variant={row.role === 'primary' ? 'default' : 'secondary'}>
          {tRoles(row.role)}
        </Badge>
        {row.suspended && (
          <p className="text-muted-foreground mt-1 text-xs">{t('suspended')}</p>
        )}
      </TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { name: row.fullName })}
          actions={[
            {
              label: t('appPhone'),
              icon: SmartphoneIcon,
              // Starts loading as the dialog opens. The phone is the person's: the
              // same in all their units.
              onSelect: () => setDevices(loadUserDevices(row.userId, locale)),
            },
          ]}
        />
        <AppDeviceDialog
          userId={row.userId}
          name={row.fullName}
          data={devices}
          onOpenChange={(open) => !open && setDevices(null)}
        />
      </TableCell>
    </TableRow>
  );
}
