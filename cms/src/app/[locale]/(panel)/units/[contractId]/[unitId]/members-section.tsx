'use client';

import {
  BanIcon,
  CalendarClockIcon,
  PauseCircleIcon,
  PlayCircleIcon,
  SmartphoneIcon,
  ShieldIcon,
  UserMinusIcon,
  UserPlusIcon,
  UsersIcon,
} from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState, useTransition } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { RowActions } from '@/components/page/row-actions';
import { Avatar, AvatarFallback } from '@/components/ui/avatar';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardAction,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import type { components } from '@/lib/api/schema';
import { scheduledDays } from '@/lib/schedule';
import {
  loadMemberRestrictions,
  type MemberRestrictions,
} from '@/lib/restrictions/actions';
import { AppDeviceDialog } from '../../../app-users/app-device-dialog';
import { loadUserDevices } from '../../../app-users/device-actions';
import { changeMember } from './member-actions';
import {
  AddMemberDialog,
  ChangeRoleDialog,
  ROLES,
  type RoleUsage,
  type UnitIds,
} from './member-dialogs';
import { MemberRestrictionsDialog } from './member-restrictions-dialog';
import { ScheduleDialog } from './schedule-dialog';

type Contract = components['schemas']['ContractResponseDto'];
type Member = components['schemas']['MemberResponseDto'];

/** Suspended members keep their slot, so they count too. */
function roleUsage(contract: Contract, members: Member[]): RoleUsage {
  const used = (role: Member['role']) =>
    members.filter((member) => member.role === role).length;
  return {
    primary: { used: used('primary'), max: contract.maxPrimaryPerUnit },
    secondary: { used: used('secondary'), max: contract.maxSecondaryPerUnit },
    employee: { used: used('employee'), max: contract.maxEmployeePerUnit },
  };
}

/** The people of a unit: add, change role, suspend or reactivate, and remove. */
export function MembersSection({
  contract,
  unitId,
  members,
}: {
  contract: Contract;
  unitId: string;
  members: Member[];
}) {
  const t = useTranslations('members');
  const ids = { contractId: contract.id, unitId };
  const usage = roleUsage(contract, members);

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>
          <span className="flex flex-wrap gap-1.5 pt-1">
            {ROLES.map((role) => (
              <Badge
                key={role}
                variant="secondary"
                className="tabular-nums"
                title={t('usageHint')}
              >
                {t(`rolesPlural.${role}`)} {usage[role].used}/{usage[role].max}
              </Badge>
            ))}
          </span>
        </CardDescription>
        <CardAction>
          <AddMemberDialog
            ids={ids}
            usage={usage}
            trigger={
              <Button size="sm">
                <UserPlusIcon />
                {t('add')}
              </Button>
            }
          />
        </CardAction>
      </CardHeader>
      <CardContent>
        {members.length === 0 ? (
          <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-lg border border-dashed py-10 text-center text-sm">
            <UsersIcon className="size-5" />
            <p className="text-foreground font-medium">{t('empty')}</p>
            <p className="max-w-sm">{t('emptyDescription')}</p>
          </div>
        ) : (
          <div className="overflow-hidden rounded-lg border">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('person')}</TableHead>
                  <TableHead>{t('role')}</TableHead>
                  <TableHead>{t('access')}</TableHead>
                  <TableHead>{t('status')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {members.map((member) => (
                  <MemberRow
                    key={member.id}
                    member={member}
                    ids={ids}
                    usage={usage}
                    timezone={contract.timezone}
                  />
                ))}
              </TableBody>
            </Table>
          </div>
        )}
      </CardContent>
    </Card>
  );
}

function initials(name: string): string {
  return name
    .split(/\s+/)
    .slice(0, 2)
    .map((word) => word[0]?.toUpperCase() ?? '')
    .join('');
}

function MemberRow({
  member,
  ids,
  usage,
  timezone,
}: {
  member: Member;
  ids: UnitIds;
  usage: RoleUsage;
  timezone: string;
}) {
  const t = useTranslations('members');
  const locale = useLocale();
  const [dialog, setDialog] = useState<
    'role' | 'schedule' | 'suspend' | 'remove' | null
  >(null);
  const [reactivating, startReactivate] = useTransition();
  const [restrictions, setRestrictions] =
    useState<Promise<MemberRestrictions> | null>(null);
  const [devices, setDevices] = useState<ReturnType<
    typeof loadUserDevices
  > | null>(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);
  const name = member.user.fullName;
  const memberIds = { ...ids, membershipId: member.id };

  /** Runs a change and reports it; true when it worked (closes its dialog). */
  const run = async (change: 'suspend' | 'reactivate' | 'remove') => {
    const error = await changeMember(change, memberIds, locale);
    if (error) {
      toast.error(t(`errors.${error}`));
      return false;
    }
    toast.success(t(`done.${change}`, { name }));
    return true;
  };

  return (
    <TableRow className={member.suspended ? 'text-muted-foreground' : ''}>
      <TableCell className="pl-4">
        <div className="flex items-center gap-3">
          <Avatar className="size-8 rounded-lg">
            <AvatarFallback className="bg-accent text-accent-foreground rounded-lg text-xs font-semibold">
              {initials(name)}
            </AvatarFallback>
          </Avatar>
          <div className="min-w-0">
            <p className="text-foreground truncate font-medium">{name}</p>
            <p className="text-muted-foreground truncate text-xs tabular-nums">
              {member.user.phone}
              {member.user.email && ` · ${member.user.email}`}
            </p>
          </div>
        </div>
      </TableCell>
      <TableCell>
        <Badge variant={member.role === 'primary' ? 'default' : 'secondary'}>
          {t(`roles.${member.role}`)}
        </Badge>
      </TableCell>
      <TableCell>
        {member.scheduleMode === 'always'
          ? t('accessAlways')
          : t('accessScheduled', { days: scheduledDays(member.schedule) })}
      </TableCell>
      <TableCell>
        {member.suspended ? (
          <div>
            {/* A colored dot, not colored text: yellow text is unreadable on white. */}
            <Badge variant="outline">
              <span className="bg-warning size-1.5 rounded-full" />
              {t('suspended')}
            </Badge>
            <p className="text-muted-foreground mt-1 text-xs">
              {t(`suspendedBy.${member.suspendedBy ?? 'cms_user'}`)}
            </p>
          </div>
        ) : (
          <Badge variant="outline">
            <span className="bg-success size-1.5 rounded-full" />
            {t('active')}
          </Badge>
        )}
      </TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { name })}
          actions={[
            {
              label: t('changeRole'),
              icon: ShieldIcon,
              onSelect: () => setDialog('role'),
            },
            // Primary members always have access: the API rejects a schedule for them.
            ...(member.role === 'primary'
              ? []
              : [
                  {
                    label: t('schedule'),
                    icon: CalendarClockIcon,
                    onSelect: () => setDialog('schedule'),
                  },
                ]),
            {
              label: t('restrictions'),
              icon: BanIcon,
              // Starts loading as the dialog opens.
              onSelect: () =>
                setRestrictions(loadMemberRestrictions(memberIds, locale)),
            },
            {
              label: t('appDevice'),
              icon: SmartphoneIcon,
              // Starts loading as the dialog opens.
              onSelect: () =>
                setDevices(loadUserDevices(member.user.id, locale)),
            },
            member.suspended
              ? {
                  label: reactivating ? t('reactivating') : t('reactivate'),
                  icon: PlayCircleIcon,
                  // Giving access back needs no confirmation.
                  onSelect: () =>
                    startReactivate(() => run('reactivate').then()),
                }
              : {
                  label: t('suspend'),
                  icon: PauseCircleIcon,
                  onSelect: () => setDialog('suspend'),
                },
            {
              label: t('remove'),
              icon: UserMinusIcon,
              onSelect: () => setDialog('remove'),
              destructive: true,
            },
          ]}
        />
        <ChangeRoleDialog
          ids={ids}
          membershipId={member.id}
          name={name}
          current={member.role}
          usage={usage}
          open={dialog === 'role'}
          onOpenChange={onOpenChange}
        />
        <ScheduleDialog
          ids={memberIds}
          name={name}
          timezone={timezone}
          schedule={member.schedule}
          open={dialog === 'schedule'}
          onOpenChange={onOpenChange}
        />
        <AppDeviceDialog
          userId={member.user.id}
          name={name}
          data={devices}
          onOpenChange={(open) => !open && setDevices(null)}
        />
        <MemberRestrictionsDialog
          ids={memberIds}
          name={name}
          data={restrictions}
          onOpenChange={(open) => !open && setRestrictions(null)}
        />
        <ConfirmDialog
          title={t('suspendConfirm.title', { name })}
          description={t('suspendConfirm.description')}
          confirmLabel={t('suspendConfirm.confirm')}
          pendingLabel={t('suspendConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'suspend'}
          onOpenChange={onOpenChange}
          onConfirm={() => run('suspend')}
        />
        <ConfirmDialog
          title={t('removeConfirm.title', { name })}
          description={t('removeConfirm.description')}
          confirmLabel={t('removeConfirm.confirm')}
          pendingLabel={t('removeConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'remove'}
          onOpenChange={onOpenChange}
          onConfirm={() => run('remove')}
        />
      </TableCell>
    </TableRow>
  );
}
