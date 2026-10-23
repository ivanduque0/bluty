'use client';

import { Loader2Icon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useId, useRef, useState, type FormEvent, type ReactNode } from 'react';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Button } from '@/components/ui/button';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldLabel,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import type { Guarded, ProvisioningFailure } from './actions';

/**
 * Shows something secret (provisioning data, a Wi-Fi password) only after the user
 * confirms their own password (ADR-0013). Closing forgets everything, so opening again
 * asks again; an answer that arrives after closing is dropped.
 */
export function PasswordGateDialog<T>({
  title,
  description,
  shownDescription,
  submitLabel,
  notFound,
  request,
  open,
  onOpenChange,
  children,
}: {
  title: string;
  description: string;
  shownDescription: string;
  submitLabel: string;
  /** What `not_found` means here (the controller, the network…). */
  notFound: string;
  request: (password: string) => Promise<Guarded<T>>;
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** What to show once the password was right. */
  children: (data: T) => ReactNode;
}) {
  const t = useTranslations('devices.passwordGate');
  const inputId = useId();
  const [password, setPassword] = useState('');
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<ProvisioningFailure | null>(null);
  const [data, setData] = useState<T | null>(null);
  // Bumped on close: an answer that arrives after closing is dropped, not shown on reopening.
  const counter = useRef(0);

  const close = (next: boolean) => {
    if (next) return onOpenChange(true);
    counter.current += 1;
    setPending(false);
    setPassword('');
    setError(null);
    setData(null);
    onOpenChange(false);
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    const current = counter.current;
    setPending(true);
    // A rejected action (not an error result) must not leave the button pending.
    const result = await request(password).catch(
      () => ({ error: 'unavailable' }) as const,
    );
    if (current !== counter.current) return;
    setPending(false);
    if (result.error) {
      setError(result.error);
      return;
    }
    setPassword('');
    setError(null);
    setData(result.data);
  };

  return (
    <Dialog open={open} onOpenChange={close}>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription>
            {data !== null ? shownDescription : description}
          </DialogDescription>
        </DialogHeader>

        {data !== null ? (
          <div className="flex flex-col gap-3">
            {children(data)}
            <DialogFooter>
              <Button type="button" onClick={() => close(false)}>
                {t('close')}
              </Button>
            </DialogFooter>
          </div>
        ) : (
          <form onSubmit={submit} className="flex flex-col gap-4">
            {error && error !== 'wrong_password' && (
              <Alert variant="destructive">
                <AlertDescription>
                  {error === 'not_found' ? notFound : t(`errors.${error}`)}
                </AlertDescription>
              </Alert>
            )}
            <Field data-invalid={error === 'wrong_password'}>
              <FieldLabel htmlFor={inputId}>{t('password')}</FieldLabel>
              <Input
                id={inputId}
                type="password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                autoComplete="current-password"
                maxLength={128}
                required
                aria-invalid={error === 'wrong_password'}
              />
              {error === 'wrong_password' ? (
                <FieldError>{t('errors.wrong_password')}</FieldError>
              ) : (
                <FieldDescription>{t('passwordHint')}</FieldDescription>
              )}
            </Field>
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => close(false)}
              >
                {t('cancel')}
              </Button>
              <Button type="submit" disabled={pending || password === ''}>
                {pending && <Loader2Icon className="animate-spin" />}
                {pending ? t('pending') : submitLabel}
              </Button>
            </DialogFooter>
          </form>
        )}
      </DialogContent>
    </Dialog>
  );
}
