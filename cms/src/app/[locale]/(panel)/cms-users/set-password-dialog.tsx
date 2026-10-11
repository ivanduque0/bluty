'use client';

import { Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState } from 'react';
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
} from '@/components/ui/dialog';
import { FieldGroup } from '@/components/ui/field';
import { setCmsUserPassword, type SetPasswordState } from './actions';

/** A super admin sets another CMS user's password: the new one, typed twice. */
export function SetPasswordDialog({
  user,
  open,
  onOpenChange,
}: {
  user: { id: string; fullName: string };
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('cmsUsers.setPassword');

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{t('title', { name: user.fullName })}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts empty. */}
        <SetPasswordForm
          user={user}
          onSaved={() => {
            toast.success(t('saved', { name: user.fullName }));
            onOpenChange(false);
          }}
        />
      </DialogContent>
    </Dialog>
  );
}

function SetPasswordForm({
  user,
  onSaved,
}: {
  user: { id: string };
  onSaved: () => void;
}) {
  const t = useTranslations('cmsUsers.setPassword');
  const locale = useLocale();
  // Controlled: React resets the form after a failed submit.
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [state, action, pending] = useActionState<SetPasswordState, FormData>(
    async (previous, form) => {
      const next = await setCmsUserPassword(previous, form);
      if (next.saved) onSaved();
      return next;
    },
    {},
  );

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="id" value={user.id} />
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <NewPasswordFields
          id="set-password"
          name="newPassword"
          label={t('newPassword')}
          value={password}
          onChange={setPassword}
          confirmation={confirmation}
          onConfirmationChange={setConfirmation}
          withGenerator
          problem={state.problem}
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
          {pending ? t('saving') : t('save')}
        </Button>
      </DialogFooter>
    </form>
  );
}
