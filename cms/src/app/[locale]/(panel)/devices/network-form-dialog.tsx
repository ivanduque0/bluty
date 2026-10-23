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
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import type { components } from '@/lib/api/schema';
import { saveNetwork, type NetworkFormState } from './actions';

type Network = components['schemas']['DeviceNetworkResponseDto'];
type Name = 'name' | 'ssid' | 'password' | 'netmask' | 'gateway';

/** Add a device network (no `network`) or edit one; an empty password keeps the current one. */
export function NetworkFormDialog({
  contractId,
  network,
  trigger,
  open: openProp,
  onOpenChange,
}: {
  contractId: string;
  network?: Network;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('devices.networks.form');
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      {trigger && <DialogTrigger asChild>{trigger}</DialogTrigger>}
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {network ? t('editTitle') : t('createTitle')}
          </DialogTitle>
          <DialogDescription>
            {network ? t('editDescription') : t('createDescription')}
          </DialogDescription>
        </DialogHeader>
        <NetworkForm
          contractId={contractId}
          network={network}
          onSaved={() => setOpen(false)}
        />
      </DialogContent>
    </Dialog>
  );
}

function NetworkForm({
  contractId,
  network,
  onSaved,
}: {
  contractId: string;
  network?: Network;
  onSaved: () => void;
}) {
  const t = useTranslations('devices.networks.form');
  const locale = useLocale();
  // Controlled: React resets the form after a failed submit.
  const [values, setValues] = useState<Record<Name, string>>({
    name: network?.name ?? '',
    ssid: network?.ssid ?? '',
    password: '',
    netmask: network?.netmask ?? '',
    gateway: network?.gateway ?? '',
  });
  const [state, action, pending] = useActionState<NetworkFormState, FormData>(
    async (previous, form) => {
      const next = await saveNetwork(previous, form);
      if (next.saved) {
        toast.success(network ? t('saved') : t('created'));
        onSaved();
      }
      return next;
    },
    {},
  );

  /** The message under a field, if it has one. */
  const error = (name: Name): string | null => {
    if (name === 'name' && state.taken) return t('errors.nameTaken');
    if (name === 'netmask' && state.devicesOutside) {
      return t('errors.devicesOutside');
    }
    return state.invalid?.includes(name) ? t(`errors.${name}`) : null;
  };

  const input = (
    name: Name,
    props: React.ComponentProps<typeof Input>,
    hint?: string,
  ) => {
    const message = error(name);
    const id = `network-${name}`;
    return (
      <Field data-invalid={!!message}>
        <FieldLabel htmlFor={id}>{t(name)}</FieldLabel>
        <Input
          id={id}
          name={name}
          value={values[name]}
          onChange={(event) =>
            setValues((current) => ({ ...current, [name]: event.target.value }))
          }
          autoComplete="off"
          aria-invalid={!!message}
          {...props}
        />
        {message ? (
          <FieldError>{message}</FieldError>
        ) : (
          hint && <FieldDescription>{hint}</FieldDescription>
        )}
      </Field>
    );
  };

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="contractId" value={contractId} />
      {network && <input type="hidden" name="networkId" value={network.id} />}
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        {input('name', {
          placeholder: t('namePlaceholder'),
          minLength: 2,
          maxLength: 60,
          required: true,
          autoFocus: true,
        })}
        {input('ssid', { maxLength: 32, required: true }, t('ssidHint'))}
        {input(
          'password',
          {
            type: 'password',
            autoComplete: 'new-password',
            maxLength: 63,
            required: !network,
          },
          network ? t('passwordKeepHint') : t('passwordHint'),
        )}
        <div className="grid gap-4 sm:grid-cols-2">
          {input('netmask', {
            placeholder: '255.255.255.0',
            inputMode: 'decimal',
            required: true,
            className: 'font-mono',
          })}
          {input('gateway', {
            placeholder: '192.168.1.1',
            inputMode: 'decimal',
            required: true,
            className: 'font-mono',
          })}
        </div>
        <FieldDescription>{t('gatewayHint')}</FieldDescription>
      </FieldGroup>
      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {network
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
