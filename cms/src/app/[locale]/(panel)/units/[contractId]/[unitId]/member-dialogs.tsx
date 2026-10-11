'use client';

import { ArrowLeftIcon, Loader2Icon, UserCheckIcon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import {
  useActionState,
  useState,
  useTransition,
  type FormEvent,
  type ReactNode,
} from 'react';
import { toast } from 'sonner';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Button } from '@/components/ui/button';
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldGroup,
  FieldLabel,
  FieldLegend,
  FieldSet,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import { cn } from '@/lib/utils';
import {
  addMember,
  changeRole,
  lookupPhone,
  type AddMemberState,
  type ChangeRoleState,
  type MemberRole,
  type PhoneLookup,
} from './member-actions';

export const ROLES: MemberRole[] = ['primary', 'secondary', 'employee'];

/** How many members each role has in the unit (suspended ones count) and its limit. */
export type RoleUsage = Record<MemberRole, { used: number; max: number }>;

export interface UnitIds {
  contractId: string;
  unitId: string;
}

/**
 * The three roles as radio cards, each with its slots ("1/2"). A full role can't be
 * chosen, except the member's `current` one.
 */
function RolePicker({
  value,
  onChange,
  usage,
  current,
}: {
  value: MemberRole | undefined;
  onChange: (role: MemberRole) => void;
  usage: RoleUsage;
  current?: MemberRole;
}) {
  const t = useTranslations('members');

  return (
    <FieldSet>
      <FieldLegend variant="label">{t('form.role')}</FieldLegend>
      <div className="grid gap-2">
        {ROLES.map((role) => {
          const { used, max } = usage[role];
          const full = role !== current && used >= max;
          return (
            <label
              key={role}
              className={cn(
                'has-checked:border-primary has-checked:bg-primary/5 flex cursor-pointer items-start gap-3 rounded-lg border p-3 transition-colors',
                full && 'cursor-not-allowed opacity-50',
              )}
            >
              <input
                type="radio"
                name="role"
                value={role}
                checked={value === role}
                onChange={() => onChange(role)}
                disabled={full}
                required
                className="accent-primary mt-0.5"
              />
              <span className="grid flex-1 gap-0.5">
                <span className="flex items-center justify-between gap-2 text-sm font-medium">
                  {t(`roles.${role}`)}
                  <span className="text-muted-foreground text-xs font-normal tabular-nums">
                    {full ? t('form.roleFull') : t('form.slots', { used, max })}
                  </span>
                </span>
                <span className="text-muted-foreground text-xs">
                  {t(`roleDescriptions.${role}`)}
                </span>
              </span>
            </label>
          );
        })}
      </div>
    </FieldSet>
  );
}

/** Adds a member in two steps: the phone first, then the role (and a name if new). */
export function AddMemberDialog({
  ids,
  usage,
  trigger,
}: {
  ids: UnitIds;
  usage: RoleUsage;
  trigger: ReactNode;
}) {
  const t = useTranslations('members.form');
  const [open, setOpen] = useState(false);

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>{trigger}</DialogTrigger>
      <DialogContent className="sm:max-w-md">
        {/* Mounted only while open, so every opening starts again from the phone. */}
        <AddMemberSteps
          ids={ids}
          usage={usage}
          onSaved={() => {
            toast.success(t('added'));
            setOpen(false);
          }}
        />
      </DialogContent>
    </Dialog>
  );
}

function AddMemberSteps({
  ids,
  usage,
  onSaved,
}: {
  ids: UnitIds;
  usage: RoleUsage;
  onSaved: () => void;
}) {
  const t = useTranslations('members.form');
  const [lookup, setLookup] = useState<PhoneLookup | null>(null);

  return (
    <>
      <DialogHeader>
        <DialogTitle>{t('addTitle')}</DialogTitle>
        <DialogDescription>
          {lookup ? t('detailsDescription') : t('phoneDescription')}
        </DialogDescription>
      </DialogHeader>
      {lookup ? (
        <MemberDetailsStep
          ids={ids}
          usage={usage}
          lookup={lookup}
          onBack={() => setLookup(null)}
          onSaved={onSaved}
        />
      ) : (
        <PhoneStep ids={ids} onFound={setLookup} />
      )}
    </>
  );
}

function PhoneStep({
  ids,
  onFound,
}: {
  ids: UnitIds;
  onFound: (lookup: PhoneLookup) => void;
}) {
  const t = useTranslations('members.form');
  const locale = useLocale();
  const [phone, setPhone] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const submit = (event: FormEvent) => {
    event.preventDefault();
    startTransition(async () => {
      const result = await lookupPhone(
        ids.contractId,
        ids.unitId,
        phone,
        locale,
      );
      if (result.error) return setError(result.error);
      if (result.lookup.alreadyInUnit) return setError('already_in_unit');
      setError(null);
      onFound(result.lookup);
    });
  };
  const fieldError = error === 'invalid_phone' || error === 'already_in_unit';

  return (
    <form onSubmit={submit}>
      <div className="space-y-4">
        {error && !fieldError && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${error}`)}</AlertDescription>
          </Alert>
        )}
        <Field data-invalid={fieldError}>
          <FieldLabel htmlFor="member-phone">{t('phone')}</FieldLabel>
          <Input
            id="member-phone"
            type="tel"
            inputMode="tel"
            autoComplete="off"
            value={phone}
            onChange={(event) => setPhone(event.target.value)}
            placeholder="0412-123-4567"
            maxLength={32}
            required
            autoFocus
            aria-invalid={fieldError}
          />
          {fieldError ? (
            <FieldError>{t(`errors.${error}`)}</FieldError>
          ) : (
            <FieldDescription>{t('phoneHint')}</FieldDescription>
          )}
        </Field>
      </div>
      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {pending ? t('searching') : t('continue')}
        </Button>
      </DialogFooter>
    </form>
  );
}

function MemberDetailsStep({
  ids,
  usage,
  lookup,
  onBack,
  onSaved,
}: {
  ids: UnitIds;
  usage: RoleUsage;
  lookup: PhoneLookup;
  onBack: () => void;
  onSaved: () => void;
}) {
  const t = useTranslations('members.form');
  const locale = useLocale();
  // The first role with room, so the common case is one click.
  const [role, setRole] = useState<MemberRole | undefined>(
    ROLES.find((r) => usage[r].used < usage[r].max),
  );
  // Controlled: React resets the form after a failed submit.
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [state, action, pending] = useActionState<AddMemberState, FormData>(
    async (previous, form) => {
      const next = await addMember(previous, form);
      if (next.saved) onSaved();
      return next;
    },
    {},
  );
  const invalid = (field: 'fullName' | 'email') =>
    state.invalid?.includes(field) ?? false;
  const isNew = lookup.existingUserName === null;
  const noRoom = ROLES.every((r) => usage[r].used >= usage[r].max);

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="contractId" value={ids.contractId} />
      <input type="hidden" name="unitId" value={ids.unitId} />
      <input type="hidden" name="phone" value={lookup.phone} />

      <FieldGroup>
        {state.error && state.error !== 'email_taken' && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}

        {/* Who: an existing account keeps its name; a new one needs it. */}
        <div className="bg-muted/50 flex items-center gap-3 rounded-lg p-3 text-sm">
          <UserCheckIcon className="text-muted-foreground size-4 shrink-0" />
          <div className="min-w-0 flex-1">
            <p className="font-medium">
              {lookup.existingUserName ?? t('newAccount')}
            </p>
            <p className="text-muted-foreground tabular-nums">{lookup.phone}</p>
          </div>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            onClick={onBack}
            disabled={pending}
          >
            <ArrowLeftIcon />
            {t('changePhone')}
          </Button>
        </div>

        {isNew && (
          <>
            <Field data-invalid={invalid('fullName')}>
              <FieldLabel htmlFor="member-name">{t('fullName')}</FieldLabel>
              <Input
                id="member-name"
                name="fullName"
                value={fullName}
                onChange={(event) => setFullName(event.target.value)}
                autoComplete="off"
                minLength={2}
                maxLength={120}
                required
                autoFocus
                aria-invalid={invalid('fullName')}
              />
              {invalid('fullName') && (
                <FieldError>{t('errors.fullName')}</FieldError>
              )}
            </Field>
            <Field data-invalid={invalid('email')}>
              <FieldLabel htmlFor="member-email">
                {t('email')}
                <span className="text-muted-foreground font-normal">
                  {t('optional')}
                </span>
              </FieldLabel>
              <Input
                id="member-email"
                name="email"
                type="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                autoComplete="off"
                maxLength={254}
                aria-invalid={invalid('email')}
              />
              {invalid('email') && (
                <FieldError>
                  {t(
                    state.error === 'email_taken'
                      ? 'errors.email_taken'
                      : 'errors.email',
                  )}
                </FieldError>
              )}
            </Field>
          </>
        )}

        <RolePicker value={role} onChange={setRole} usage={usage} />
        {noRoom && (
          <p className="text-muted-foreground text-sm">{t('noRoom')}</p>
        )}
      </FieldGroup>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending || !role}>
          {pending && <Loader2Icon className="animate-spin" />}
          {pending ? t('adding') : t('add')}
        </Button>
      </DialogFooter>
    </form>
  );
}

/** Moves a member to another role, within its limit. */
export function ChangeRoleDialog({
  ids,
  membershipId,
  name,
  current,
  usage,
  open,
  onOpenChange,
}: {
  ids: UnitIds;
  membershipId: string;
  name: string;
  current: MemberRole;
  usage: RoleUsage;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('members.form');

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{t('roleTitle', { name })}</DialogTitle>
          <DialogDescription>{t('roleDescription')}</DialogDescription>
        </DialogHeader>
        <ChangeRoleForm
          ids={ids}
          membershipId={membershipId}
          current={current}
          usage={usage}
          onSaved={() => {
            toast.success(t('roleChanged'));
            onOpenChange(false);
          }}
        />
      </DialogContent>
    </Dialog>
  );
}

function ChangeRoleForm({
  ids,
  membershipId,
  current,
  usage,
  onSaved,
}: {
  ids: UnitIds;
  membershipId: string;
  current: MemberRole;
  usage: RoleUsage;
  onSaved: () => void;
}) {
  const t = useTranslations('members.form');
  const locale = useLocale();
  const [role, setRole] = useState<MemberRole>(current);
  const [state, action, pending] = useActionState<ChangeRoleState, FormData>(
    async (previous, form) => {
      const next = await changeRole(previous, form);
      if (next.saved) onSaved();
      return next;
    },
    {},
  );

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="contractId" value={ids.contractId} />
      <input type="hidden" name="unitId" value={ids.unitId} />
      <input type="hidden" name="membershipId" value={membershipId} />

      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <RolePicker
          value={role}
          onChange={setRole}
          usage={usage}
          current={current}
        />
      </FieldGroup>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending || role === current}>
          {pending && <Loader2Icon className="animate-spin" />}
          {pending ? t('saving') : t('save')}
        </Button>
      </DialogFooter>
    </form>
  );
}
