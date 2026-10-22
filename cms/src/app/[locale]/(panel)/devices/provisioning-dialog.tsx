'use client';

import { CheckIcon, CopyIcon, Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useRef, useState, type FormEvent } from 'react';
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
import {
  getProvisioning,
  type Provisioning,
  type ProvisioningFailure,
} from './actions';

/** The command firmware/FLASHING.md runs to build the controller's NVS image. */
function provisionCommand({ controllerId, secret, gateIds }: Provisioning) {
  const gates = gateIds.map((gateId) => ` --gate ${gateId}`).join('');
  // "=": a base64url secret may start with "-", which argparse would read as an option.
  return `python tools/provision.py --controller-id ${controllerId} --secret=${secret}${gates} --output ~/nvs.bin`;
}

/**
 * The controller's current secret and gates, to provision its board without rotating the
 * secret, so no phone has to sync again (ADR-0013). Asks for the user's password first;
 * closing forgets everything, so opening again asks again.
 */
export function ProvisioningDialog({
  contractId,
  controller,
  open,
  onOpenChange,
}: {
  contractId: string;
  controller: { id: string; name: string };
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('devices.provisioning');
  const locale = useLocale();
  const [password, setPassword] = useState('');
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<ProvisioningFailure | null>(null);
  const [data, setData] = useState<Provisioning | null>(null);
  const [copied, setCopied] = useState(false);
  // Bumped on close: an answer that arrives after closing is dropped, not shown on reopening.
  const request = useRef(0);

  const close = (next: boolean) => {
    if (next) return onOpenChange(true);
    request.current += 1;
    setPending(false);
    setPassword('');
    setError(null);
    setData(null);
    setCopied(false);
    onOpenChange(false);
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    const current = request.current;
    setPending(true);
    const result = await getProvisioning(
      { contractId, controllerId: controller.id },
      password,
      locale,
    );
    if (current !== request.current) return;
    setPending(false);
    if (result.error) {
      setError(result.error);
      return;
    }
    setPassword('');
    setError(null);
    setData(result.data);
  };

  const command =
    data && data.gateIds.length > 0 ? provisionCommand(data) : null;
  const copy = async () => {
    if (!command) return;
    await navigator.clipboard.writeText(command);
    setCopied(true);
  };

  return (
    <Dialog open={open} onOpenChange={close}>
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>{t('title', { name: controller.name })}</DialogTitle>
          <DialogDescription>
            {data ? t('shownDescription') : t('description')}
          </DialogDescription>
        </DialogHeader>

        {data ? (
          <div className="flex flex-col gap-3">
            <Value label={t('controllerId')} value={data.controllerId} />
            <Value label={t('secret')} value={data.secret} />
            <div>
              <p className="text-sm font-medium">{t('gates')}</p>
              {data.gateIds.map((gateId) => (
                <code key={gateId} className="block font-mono text-sm">
                  {gateId}
                </code>
              ))}
            </div>
            {command ? (
              <div>
                <p className="text-sm font-medium">{t('command')}</p>
                <div className="bg-muted flex items-start gap-2 rounded-lg p-3">
                  <code className="min-w-0 flex-1 font-mono text-xs break-all select-all">
                    {command}
                  </code>
                  <Button
                    type="button"
                    variant="outline"
                    size="sm"
                    onClick={copy}
                    aria-label={t('copyCommand')}
                  >
                    {copied ? <CheckIcon /> : <CopyIcon />}
                    {copied ? t('copied') : t('copy')}
                  </Button>
                </div>
              </div>
            ) : (
              <Alert variant="destructive">
                <AlertDescription>{t('noGates')}</AlertDescription>
              </Alert>
            )}
            <Alert>
              <AlertDescription>{t('warning')}</AlertDescription>
            </Alert>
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
                <AlertDescription>{t(`errors.${error}`)}</AlertDescription>
              </Alert>
            )}
            <Field data-invalid={error === 'wrong_password'}>
              <FieldLabel htmlFor="provisioning-password">
                {t('password')}
              </FieldLabel>
              <Input
                id="provisioning-password"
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
                {pending ? t('pending') : t('submit')}
              </Button>
            </DialogFooter>
          </form>
        )}
      </DialogContent>
    </Dialog>
  );
}

function Value({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-sm font-medium">{label}</p>
      <code className="font-mono text-sm break-all select-all">{value}</code>
    </div>
  );
}
