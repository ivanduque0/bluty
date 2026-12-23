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
  FieldLabel,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';

/** What a create/rename Server Action returns to the dialog. */
export type NameFormState = {
  saved?: boolean;
  /** `invalid` and `taken` are shown under the field; the rest above the form. */
  error?: 'invalid' | 'taken' | 'not_found' | 'unavailable';
  /** What the user typed, so a failed submit doesn't wipe the form. */
  value?: string;
};

/**
 * Create or rename something that has a name (a unit, a gate). The texts come
 * from `namespace` (createTitle, label, errors.taken…). The form posts `name`, `locale`
 * and the `hidden` fields to `action`. Opens from its `trigger`, or from outside
 * through `open`/`onOpenChange` (e.g. a row's menu). `children` are more fields of the
 * form, under the name.
 */
export function NameFormDialog({
  namespace,
  action,
  hidden,
  current,
  maxLength,
  trigger,
  open: openProp,
  onOpenChange,
  children,
}: {
  namespace: string;
  action: (previous: NameFormState, form: FormData) => Promise<NameFormState>;
  hidden: Record<string, string>;
  /** The current name when renaming; omitted when creating. */
  current?: string;
  maxLength: number;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  children?: ReactNode;
}) {
  const t = useTranslations(namespace);
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;
  const editing = current !== undefined;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      {trigger && <DialogTrigger asChild>{trigger}</DialogTrigger>}
      <DialogContent>
        <DialogHeader>
          <DialogTitle>
            {editing ? t('editTitle') : t('createTitle')}
          </DialogTitle>
          <DialogDescription>
            {editing ? t('editDescription') : t('createDescription')}
          </DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts from a clean form. */}
        <NameForm
          namespace={namespace}
          action={action}
          hidden={hidden}
          current={current}
          maxLength={maxLength}
          onSaved={() => setOpen(false)}
        >
          {children}
        </NameForm>
      </DialogContent>
    </Dialog>
  );
}

function NameForm({
  namespace,
  action,
  hidden,
  current,
  maxLength,
  onSaved,
  children,
}: {
  namespace: string;
  action: (previous: NameFormState, form: FormData) => Promise<NameFormState>;
  hidden: Record<string, string>;
  current?: string;
  maxLength: number;
  onSaved: () => void;
  children?: ReactNode;
}) {
  const t = useTranslations(namespace);
  const locale = useLocale();
  const editing = current !== undefined;
  const [state, submit, pending] = useActionState<NameFormState, FormData>(
    async (previous, form) => {
      const next = await action(previous, form);
      if (next.saved) {
        toast.success(editing ? t('saved') : t('created'));
        onSaved();
      }
      return next;
    },
    {},
  );
  const fieldError =
    state.error === 'invalid' || state.error === 'taken' ? state.error : null;
  const fieldId = `${namespace.replaceAll('.', '-')}-name`;

  return (
    <form action={submit}>
      <input type="hidden" name="locale" value={locale} />
      {Object.entries(hidden).map(([name, value]) => (
        <input key={name} type="hidden" name={name} value={value} />
      ))}

      <div className="space-y-4">
        {state.error && !fieldError && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <Field data-invalid={!!fieldError}>
          <FieldLabel htmlFor={fieldId}>{t('label')}</FieldLabel>
          <Input
            id={fieldId}
            name="name"
            // After a failed submit React resets the form, so it refills from what was typed.
            defaultValue={state.value ?? current ?? ''}
            placeholder={t('labelPlaceholder')}
            maxLength={maxLength}
            required
            autoFocus
            aria-invalid={!!fieldError}
          />
          {fieldError ? (
            <FieldError>{t(`errors.${fieldError}`)}</FieldError>
          ) : (
            <FieldDescription>{t('labelDescription')}</FieldDescription>
          )}
        </Field>
        {children}
      </div>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {editing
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
