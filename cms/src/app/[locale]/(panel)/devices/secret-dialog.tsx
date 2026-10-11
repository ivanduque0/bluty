'use client';

import { CheckIcon, CopyIcon, KeyRoundIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useState } from 'react';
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

export interface OneTimeSecret {
  title: string;
  description: string;
  value: string;
}

/**
 * Shows a controller secret or a pair key, which the API returns only once. It closes
 * only through its button, so a stray click outside can't lose it.
 */
export function SecretDialog({
  secret,
  onClose,
}: {
  /** Open while set. */
  secret: OneTimeSecret | null;
  onClose: () => void;
}) {
  const t = useTranslations('devices.secret');
  const [copied, setCopied] = useState(false);

  const copy = async () => {
    if (!secret) return;
    await navigator.clipboard.writeText(secret.value);
    setCopied(true);
  };

  return (
    <Dialog
      open={secret !== null}
      onOpenChange={(open) => {
        if (open) return;
        setCopied(false);
        onClose();
      }}
    >
      <DialogContent
        showCloseButton={false}
        onInteractOutside={(event) => event.preventDefault()}
        onEscapeKeyDown={(event) => event.preventDefault()}
      >
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <KeyRoundIcon className="size-4" />
            {secret?.title}
          </DialogTitle>
          <DialogDescription>{secret?.description}</DialogDescription>
        </DialogHeader>
        <div className="bg-muted flex items-center gap-2 rounded-lg p-3">
          <code className="min-w-0 flex-1 font-mono text-sm break-all select-all">
            {secret?.value}
          </code>
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={copy}
            aria-label={t('copy')}
          >
            {copied ? <CheckIcon /> : <CopyIcon />}
            {copied ? t('copied') : t('copy')}
          </Button>
        </div>
        <Alert>
          <AlertDescription>{t('onlyOnce')}</AlertDescription>
        </Alert>
        <DialogFooter>
          <Button
            type="button"
            onClick={() => {
              setCopied(false);
              onClose();
            }}
          >
            {t('done')}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
