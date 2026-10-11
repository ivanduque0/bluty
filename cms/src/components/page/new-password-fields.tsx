'use client';

import {
  CheckIcon,
  CopyIcon,
  EyeIcon,
  EyeOffIcon,
  WandSparklesIcon,
} from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldLabel,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import {
  generatePassword,
  PASSWORD_MAX,
  PASSWORD_MIN,
  type NewPasswordProblem,
} from '@/lib/password';

/**
 * A new password, with show/hide, and optionally its confirmation, a copy button and a
 * generator (for passwords an admin hands over). Controlled by the form, which also
 * decides which `problem` to show after a submit.
 */
export function NewPasswordFields({
  id,
  name,
  label,
  value,
  onChange,
  confirmation,
  onConfirmationChange,
  withGenerator,
  problem,
  serverError,
}: {
  id: string;
  name: string;
  label: string;
  value: string;
  onChange: (value: string) => void;
  /** Asks for it twice when set. */
  confirmation?: string;
  onConfirmationChange?: (value: string) => void;
  /** Generate and copy buttons, for a password someone else will use. */
  withGenerator?: boolean;
  problem?: NewPasswordProblem | null;
  /** An error from the API about the new password (e.g. same as the current one). */
  serverError?: string;
}) {
  const t = useTranslations('passwordFields');
  const [shown, setShown] = useState(false);
  const [copied, setCopied] = useState(false);
  const asksTwice = confirmation !== undefined;
  const passwordError = problem === 'length' ? t('errors.length') : serverError;

  const change = (next: string) => {
    onChange(next);
    setCopied(false);
  };

  const showButton = (
    <Button
      type="button"
      variant="outline"
      size="icon"
      onClick={() => setShown((current) => !current)}
      aria-label={shown ? t('hide') : t('show')}
    >
      {shown ? <EyeOffIcon /> : <EyeIcon />}
    </Button>
  );
  const error =
    passwordError ??
    (problem === 'mismatch' ? t('errors.mismatch') : undefined);

  // One block: both inputs close together, then a single line of help or error, so
  // the repetition reads as part of the same password, not as another field.
  return (
    <div className="space-y-3">
      <Field data-invalid={!!passwordError}>
        <FieldLabel htmlFor={id}>{label}</FieldLabel>
        <div className="flex gap-1">
          <Input
            id={id}
            name={name}
            type={shown ? 'text' : 'password'}
            value={value}
            onChange={(event) => change(event.target.value)}
            autoComplete="new-password"
            minLength={PASSWORD_MIN}
            maxLength={PASSWORD_MAX}
            required
            className="font-mono"
            aria-invalid={!!passwordError}
          />
          {showButton}
          {withGenerator && (
            <Button
              type="button"
              variant="outline"
              size="icon"
              disabled={!value}
              onClick={async () => {
                await navigator.clipboard.writeText(value);
                setCopied(true);
              }}
              aria-label={t('copy')}
            >
              {copied ? <CheckIcon /> : <CopyIcon />}
            </Button>
          )}
        </div>
      </Field>
      {asksTwice && (
        <Field data-invalid={problem === 'mismatch'}>
          <FieldLabel htmlFor={`${id}-confirmation`}>{t('confirm')}</FieldLabel>
          <div className="flex gap-1">
            <Input
              id={`${id}-confirmation`}
              name="confirmation"
              type={shown ? 'text' : 'password'}
              value={confirmation}
              onChange={(event) => onConfirmationChange?.(event.target.value)}
              autoComplete="new-password"
              maxLength={PASSWORD_MAX}
              required
              className="font-mono"
              aria-invalid={problem === 'mismatch'}
            />
            {/* The same switch: both show or hide together. */}
            {showButton}
            {/* Keeps both inputs the same width when there is a copy button above. */}
            {withGenerator && <span className="size-8 shrink-0" />}
          </div>
        </Field>
      )}
      <div className="flex flex-wrap items-center justify-between gap-2">
        {error ? (
          <FieldError>{error}</FieldError>
        ) : (
          <FieldDescription>{t('hint')}</FieldDescription>
        )}
        {withGenerator && (
          <Button
            type="button"
            variant="link"
            size="sm"
            className="h-auto px-0"
            onClick={() => {
              const generated = generatePassword();
              change(generated);
              // Nothing to retype: it was never typed.
              onConfirmationChange?.(generated);
              setShown(true);
            }}
          >
            <WandSparklesIcon />
            {t('generate')}
          </Button>
        )}
      </div>
    </div>
  );
}
