'use client';

import { useLocale, useTranslations } from 'next-intl';
import { Suspense, useTransition } from 'react';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { usePathname, useRouter } from '@/i18n/navigation';
import { routing, type Locale } from '@/i18n/routing';

/**
 * Switches language keeping the current page (/contracts ↔ /en/contracts). The current
 * page isn't known while Next.js prerenders routes with params (/contracts/[id]), so
 * the shell shows the same select, disabled, until the page is.
 */
export function LanguageSwitcher() {
  return (
    <Suspense fallback={<LanguageSelect disabled />}>
      <RoutedLanguageSelect />
    </Suspense>
  );
}

function RoutedLanguageSelect() {
  const pathname = usePathname();
  const router = useRouter();
  const [pending, startTransition] = useTransition();

  return (
    <LanguageSelect
      disabled={pending}
      onChange={(next) =>
        startTransition(() => router.replace(pathname, { locale: next }))
      }
    />
  );
}

function LanguageSelect({
  disabled,
  onChange,
}: {
  disabled?: boolean;
  onChange?: (locale: Locale) => void;
}) {
  const t = useTranslations('common');
  const locale = useLocale();

  return (
    <Select
      value={locale}
      disabled={disabled}
      onValueChange={(next) => onChange?.(next as Locale)}
    >
      <SelectTrigger size="sm" aria-label={t('language')} className="w-32">
        <SelectValue />
      </SelectTrigger>
      <SelectContent>
        {routing.locales.map((value) => (
          <SelectItem key={value} value={value}>
            {t(`languages.${value}`)}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
