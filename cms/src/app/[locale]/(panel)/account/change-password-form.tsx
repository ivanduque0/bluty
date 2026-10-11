'use client';

import { EyeIcon, EyeOffIcon, Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState } from 'react';
import { toast } from 'sonner';
import { NewPasswordFields } from '@/components/page/new-password-fields';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Button } from '@/components/ui/button';
import {
  Field,
  FieldError,
  FieldGroup,
  FieldLabel,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import { changeOwnPassword, type ChangePasswordState } from './actions';

/** Your own password: the current one to confirm it's you, then the new one twice. */
export function ChangePasswordForm() {
  const t = useTranslations('account.password');
  const locale = useLocale();
  // Controlled: React resets the form after a failed submit.
  const [current, setCurrent] = useState('');
  const [showCurrent, setShowCurrent] = useState(false);
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [state, action, pending] = useActionState<
    ChangePasswordState,
    FormData
  >(async (previous, form) => {
    const next = await changeOwnPassword(previous, form);
    if (next.saved) {
      toast.success(t('saved'));
      setCurrent('');
      setPassword('');
      setConfirmation('');
    }
    return next;
  }, {});

  return (
    <form action={action} className="max-w-md">
      <input type="hidden" name="locale" value={locale} />
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <Field data-invalid={!!state.wrongCurrent}>
          <FieldLabel htmlFor="current-password">{t('current')}</FieldLabel>
          <div className="flex gap-1">
            <Input
              id="current-password"
              name="currentPassword"
              type={showCurrent ? 'text' : 'password'}
              value={current}
              onChange={(event) => setCurrent(event.target.value)}
              autoComplete="current-password"
              maxLength={128}
              required
              aria-invalid={!!state.wrongCurrent}
            />
            <Button
              type="button"
              variant="outline"
              size="icon"
              onClick={() => setShowCurrent((shown) => !shown)}
              aria-label={showCurrent ? t('hideCurrent') : t('showCurrent')}
            >
              {showCurrent ? <EyeOffIcon /> : <EyeIcon />}
            </Button>
          </div>
          {state.wrongCurrent && (
            <FieldError>{t('errors.wrongCurrent')}</FieldError>
          )}
        </Field>
        <NewPasswordFields
          id="new-password"
          name="newPassword"
          label={t('new')}
          value={password}
          onChange={setPassword}
          confirmation={confirmation}
          onConfirmationChange={setConfirmation}
          problem={state.problem}
          serverError={state.unchanged ? t('errors.unchanged') : undefined}
        />
      </FieldGroup>
      <p className="text-muted-foreground mt-4 text-sm">{t('sessionsNote')}</p>
      <Button type="submit" className="mt-4" disabled={pending}>
        {pending && <Loader2Icon className="animate-spin" />}
        {pending ? t('saving') : t('save')}
      </Button>
    </form>
  );
}
