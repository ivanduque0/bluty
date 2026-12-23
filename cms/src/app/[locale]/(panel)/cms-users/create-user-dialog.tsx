'use client';

import { Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState, type ReactNode } from 'react';
import { toast } from 'sonner';
import { NewPasswordFields } from '@/components/page/new-password-fields';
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
  FieldError,
  FieldGroup,
  FieldLabel,
  FieldLegend,
  FieldSet,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import { createCmsUser, type CreateUserState } from './actions';

/** Creates a CMS account with an initial password the super admin hands over. */
export function CreateUserDialog({ trigger }: { trigger: ReactNode }) {
  const t = useTranslations('cmsUsers.form');
  const [open, setOpen] = useState(false);

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>{trigger}</DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{t('title')}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts from a clean form. */}
        <CreateUserForm onSaved={() => setOpen(false)} />
      </DialogContent>
    </Dialog>
  );
}

function CreateUserForm({ onSaved }: { onSaved: () => void }) {
  const t = useTranslations('cmsUsers.form');
  const locale = useLocale();
  // Controlled: React resets the form after a failed submit.
  const [values, setValues] = useState({
    fullName: '',
    email: '',
    role: 'staff',
    password: '',
  });
  const set = (name: keyof typeof values) => (value: string) =>
    setValues((current) => ({ ...current, [name]: value }));
  const [state, action, pending] = useActionState<CreateUserState, FormData>(
    async (previous, form) => {
      const next = await createCmsUser(previous, form);
      if (next.saved) {
        toast.success(t('created', { name: values.fullName.trim() }));
        onSaved();
      }
      return next;
    },
    {},
  );
  const invalid = (name: 'fullName' | 'email' | 'password') =>
    !!state.invalid?.includes(name) || (name === 'email' && !!state.emailTaken);

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <Field data-invalid={invalid('fullName')}>
          <FieldLabel htmlFor="user-name">{t('fullName')}</FieldLabel>
          <Input
            id="user-name"
            name="fullName"
            value={values.fullName}
            onChange={(event) => set('fullName')(event.target.value)}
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
          <FieldLabel htmlFor="user-email">{t('email')}</FieldLabel>
          <Input
            id="user-email"
            name="email"
            type="email"
            value={values.email}
            onChange={(event) => set('email')(event.target.value)}
            autoComplete="off"
            maxLength={254}
            required
            aria-invalid={invalid('email')}
          />
          {invalid('email') && (
            <FieldError>
              {t(state.emailTaken ? 'errors.emailTaken' : 'errors.email')}
            </FieldError>
          )}
        </Field>
        <FieldSet>
          <FieldLegend variant="label">{t('role')}</FieldLegend>
          <div className="grid gap-2">
            {(['staff', 'technician', 'super_admin'] as const).map((role) => (
              <label
                key={role}
                className="has-checked:border-primary has-checked:bg-primary/5 flex cursor-pointer items-start gap-3 rounded-lg border p-3"
              >
                <input
                  type="radio"
                  name="role"
                  value={role}
                  // Not `checked`: React resets the form after a failed submit, and this
                  // is what it resets to. Otherwise a retry would post another role.
                  defaultChecked={values.role === role}
                  onChange={() => set('role')(role)}
                  className="accent-primary mt-0.5"
                />
                <span className="grid gap-0.5">
                  <span className="text-sm font-medium">
                    {t(`roles.${role}`)}
                  </span>
                  <span className="text-muted-foreground text-xs">
                    {t(`roleDescriptions.${role}`)}
                  </span>
                </span>
              </label>
            ))}
          </div>
        </FieldSet>
        <NewPasswordFields
          id="user-password"
          name="password"
          label={t('password')}
          value={values.password}
          onChange={set('password')}
          withGenerator
          problem={invalid('password') ? 'length' : null}
        />
      </FieldGroup>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {pending ? t('creating') : t('create')}
        </Button>
      </DialogFooter>
    </form>
  );
}
