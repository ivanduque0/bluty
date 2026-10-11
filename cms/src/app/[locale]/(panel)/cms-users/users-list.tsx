'use client';

import {
  KeyRoundIcon,
  SearchIcon,
  Trash2Icon,
  UserPlusIcon,
} from 'lucide-react';
import { useFormatter, useLocale, useTranslations } from 'next-intl';
import { useDeferredValue, useState } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { RowActions } from '@/components/page/row-actions';
import { Avatar, AvatarFallback } from '@/components/ui/avatar';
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
import type { components } from '@/lib/api/schema';
import { normalize } from '@/lib/utils';
import { deleteCmsUser } from './actions';
import { CreateUserDialog } from './create-user-dialog';
import { SetPasswordDialog } from './set-password-dialog';

type CmsUser = components['schemas']['CmsUserResponseDto'];

/**
 * The CMS accounts. Everyone can see them; only super admins create and delete (the
 * API enforces it, this only hides what they can't use).
 */
export function UsersList({
  users,
  currentUserId,
  canManage,
}: {
  users: CmsUser[];
  currentUserId: string;
  canManage: boolean;
}) {
  const t = useTranslations('cmsUsers');
  // A handful of accounts, all loaded: filtered here, ignoring accents and case.
  const [query, setQuery] = useState('');
  const deferred = useDeferredValue(query);
  const needle = normalize(deferred.trim());
  const visible = needle
    ? users.filter((user) =>
        normalize(`${user.fullName} ${user.email}`).includes(needle),
      )
    : users;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3">
          <div className="relative w-full max-w-xs">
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
        {canManage ? (
          <CreateUserDialog
            trigger={
              <Button>
                <UserPlusIcon />
                {t('new')}
              </Button>
            }
          />
        ) : (
          <p className="text-muted-foreground text-sm">{t('readOnly')}</p>
        )}
      </div>
      <div className="bg-card overflow-x-auto rounded-xl border shadow-xs">
        <Table>
          <TableHeader>
            <TableRow className="bg-muted/50 hover:bg-muted/50">
              <TableHead className="pl-4">{t('name')}</TableHead>
              <TableHead>{t('role')}</TableHead>
              <TableHead>{t('createdAt')}</TableHead>
              <TableHead className="w-12 pr-4">
                <span className="sr-only">{t('actions')}</span>
              </TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {visible.length === 0 && (
              <TableRow>
                <TableCell
                  colSpan={4}
                  className="text-muted-foreground h-24 text-center"
                >
                  {t('noResults', { query: deferred.trim() })}
                </TableCell>
              </TableRow>
            )}
            {visible.map((user) => (
              <UserRow
                key={user.id}
                user={user}
                isYou={user.id === currentUserId}
                canManage={canManage}
              />
            ))}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}

function initials(name: string): string {
  return name
    .split(/\s+/)
    .slice(0, 2)
    .map((word) => word[0]?.toUpperCase() ?? '')
    .join('');
}

function UserRow({
  user,
  isYou,
  canManage,
}: {
  user: CmsUser;
  isYou: boolean;
  canManage: boolean;
}) {
  const t = useTranslations('cmsUsers');
  const format = useFormatter();
  const locale = useLocale();
  const [dialog, setDialog] = useState<'password' | 'delete' | null>(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);

  return (
    <TableRow>
      <TableCell className="pl-4">
        <div className="flex items-center gap-3">
          <Avatar className="size-8 rounded-lg">
            <AvatarFallback className="bg-accent text-accent-foreground rounded-lg text-xs font-semibold">
              {initials(user.fullName)}
            </AvatarFallback>
          </Avatar>
          <div className="min-w-0">
            <p className="flex items-center gap-2 truncate font-medium">
              {user.fullName}
              {isYou && <Badge variant="secondary">{t('you')}</Badge>}
            </p>
            <p className="text-muted-foreground truncate text-xs">
              {user.email}
            </p>
          </div>
        </div>
      </TableCell>
      <TableCell>
        <Badge variant={user.role === 'super_admin' ? 'default' : 'secondary'}>
          {t(`roles.${user.role}`)}
        </Badge>
      </TableCell>
      <TableCell className="text-muted-foreground">
        {format.dateTime(new Date(user.createdAt), { dateStyle: 'medium' })}
      </TableCell>
      <TableCell className="pr-4 text-right">
        {/* Not on your own row: you can't delete yourself, and your password is
            changed from "My account", with the current one. */}
        {canManage && !isYou && (
          <>
            <RowActions
              label={t('rowActions', { name: user.fullName })}
              actions={[
                {
                  label: t('setPassword.menu'),
                  icon: KeyRoundIcon,
                  onSelect: () => setDialog('password'),
                },
                {
                  label: t('delete'),
                  icon: Trash2Icon,
                  onSelect: () => setDialog('delete'),
                  destructive: true,
                },
              ]}
            />
            <SetPasswordDialog
              user={user}
              open={dialog === 'password'}
              onOpenChange={onOpenChange}
            />
            <ConfirmDialog
              title={t('deleteConfirm.title', { name: user.fullName })}
              description={t('deleteConfirm.description')}
              confirmLabel={t('deleteConfirm.confirm')}
              pendingLabel={t('deleteConfirm.pending')}
              cancelLabel={t('cancel')}
              open={dialog === 'delete'}
              onOpenChange={onOpenChange}
              onConfirm={async () => {
                const error = await deleteCmsUser(user.id, locale);
                if (error) {
                  toast.error(t(`errors.${error}`));
                  return false;
                }
                toast.success(t('deleted', { name: user.fullName }));
                return true;
              }}
            />
          </>
        )}
      </TableCell>
    </TableRow>
  );
}
