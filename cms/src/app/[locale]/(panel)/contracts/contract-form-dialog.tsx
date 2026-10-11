'use client';

import { Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState, type ReactNode } from 'react';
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
import { useRouter } from '@/i18n/navigation';
import type { components } from '@/lib/api/schema';
import {
  createContract,
  updateContract,
  type ContractFormState,
} from './actions';
import { browserTimeZone, TimezoneSelect } from './timezone-select';

type Contract = components['schemas']['ContractResponseDto'];

const LIMITS = [
  ['maxPrimaryPerUnit', 'primary'],
  ['maxSecondaryPerUnit', 'secondary'],
  ['maxEmployeePerUnit', 'employee'],
] as const;

/**
 * New contract (no `contract`) or edit an existing one, in a dialog. Opens from its
 * `trigger`, or from outside through `open`/`onOpenChange` (e.g. a row's menu).
 */
export function ContractFormDialog({
  contract,
  trigger,
  open: openProp,
  onOpenChange,
}: {
  contract?: Contract;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('contracts.form');
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      {trigger && <DialogTrigger asChild>{trigger}</DialogTrigger>}
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {contract ? t('editTitle') : t('createTitle')}
          </DialogTitle>
          <DialogDescription>
            {contract ? t('editDescription') : t('createDescription')}
          </DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts from a clean form. */}
        <ContractForm contract={contract} onSaved={() => setOpen(false)} />
      </DialogContent>
    </Dialog>
  );
}

function ContractForm({
  contract,
  onSaved,
}: {
  contract?: Contract;
  onSaved: () => void;
}) {
  const t = useTranslations('contracts.form');
  const locale = useLocale();
  const router = useRouter();
  const [state, action, pending] = useActionState<ContractFormState, FormData>(
    async (previous, form) => {
      const next = await (contract ? updateContract : createContract)(
        previous,
        form,
      );
      if (next.savedId) {
        toast.success(contract ? t('saved') : t('created'));
        onSaved();
        if (!contract) router.push(`/contracts/${next.savedId}`);
      }
      return next;
    },
    {},
  );

  // After a failed submit React resets the form, so it refills from what was typed.
  const value = (name: string, fallback: string | number | null = '') =>
    state.values?.[name] ?? String(fallback ?? '');
  const invalid = (name: string) =>
    state.invalid?.includes(name as never) ?? false;
  const limitsInvalid = LIMITS.some(([name]) => invalid(name));

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      {contract && <input type="hidden" name="id" value={contract.id} />}
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}

        <Field data-invalid={invalid('name')}>
          <FieldLabel htmlFor="contract-name">{t('name')}</FieldLabel>
          <Input
            id="contract-name"
            name="name"
            defaultValue={value('name', contract?.name)}
            placeholder={t('namePlaceholder')}
            minLength={2}
            maxLength={120}
            required
            autoFocus
            aria-invalid={invalid('name')}
          />
          {invalid('name') && <FieldError>{t('errors.name')}</FieldError>}
        </Field>

        <Field data-invalid={invalid('address')}>
          <FieldLabel htmlFor="contract-address">
            {t('address')}
            <span className="text-muted-foreground font-normal">
              {t('optional')}
            </span>
          </FieldLabel>
          <Input
            id="contract-address"
            name="address"
            defaultValue={value('address', contract?.address)}
            placeholder={t('addressPlaceholder')}
            maxLength={200}
            aria-invalid={invalid('address')}
          />
          {invalid('address') && <FieldError>{t('errors.address')}</FieldError>}
        </Field>

        <Field data-invalid={invalid('timezone')}>
          <FieldLabel htmlFor="contract-timezone">{t('timezone')}</FieldLabel>
          <TimezoneSelect
            id="contract-timezone"
            name="timezone"
            defaultValue={value(
              'timezone',
              contract?.timezone ?? browserTimeZone('America/Caracas'),
            )}
            invalid={invalid('timezone')}
          />
          {invalid('timezone') ? (
            <FieldError>{t('errors.timezone')}</FieldError>
          ) : (
            <FieldDescription>{t('timezoneDescription')}</FieldDescription>
          )}
        </Field>

        <FieldSet>
          <FieldLegend variant="label">{t('limits')}</FieldLegend>
          <FieldDescription>{t('limitsDescription')}</FieldDescription>
          <div className="grid grid-cols-3 gap-3">
            {LIMITS.map(([name, label]) => (
              <Field key={name} data-invalid={invalid(name)}>
                <FieldLabel
                  htmlFor={`contract-${name}`}
                  className="text-muted-foreground text-xs font-normal"
                >
                  {t(label)}
                </FieldLabel>
                <Input
                  id={`contract-${name}`}
                  name={name}
                  type="number"
                  inputMode="numeric"
                  min={0}
                  max={100}
                  step={1}
                  defaultValue={value(name, contract?.[name] ?? 2)}
                  required
                  aria-invalid={invalid(name)}
                />
              </Field>
            ))}
          </div>
          {limitsInvalid && <FieldError>{t('errors.limit')}</FieldError>}
        </FieldSet>
      </FieldGroup>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {contract
            ? pending
              ? t('saving')
              : t('save')
            : pending
              ? t('creating')
              : t('create')}
        </Button>
      </DialogFooter>
    </form>
  );
}
