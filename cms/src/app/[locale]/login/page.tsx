import {
  BluetoothIcon,
  CalendarClockIcon,
  ScrollTextIcon,
  type LucideIcon,
} from 'lucide-react';
import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { BrandMark } from '@/components/layout/brand-mark';
import { LanguageSwitcher } from '@/components/layout/language-switcher';
import { ThemeToggle } from '@/components/layout/theme-toggle';
import { LoginForm } from './login-form';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('auth');
  return { title: t('title') };
}

const FEATURES: { key: 'offline' | 'schedules' | 'log'; icon: LucideIcon }[] = [
  { key: 'offline', icon: BluetoothIcon },
  { key: 'schedules', icon: CalendarClockIcon },
  { key: 'log', icon: ScrollTextIcon },
];

/** Split screen: brand panel on the left (hidden on small screens), form on the right. */
export default async function LoginPage() {
  const [t, common] = await Promise.all([
    getTranslations('auth'),
    getTranslations('common'),
  ]);

  return (
    <main className="grid min-h-svh lg:grid-cols-2">
      <section className="relative hidden overflow-hidden bg-gradient-to-br from-indigo-600 via-indigo-700 to-violet-800 p-10 text-white lg:flex lg:flex-col">
        {/* Soft light blobs for depth. */}
        <div className="pointer-events-none absolute -top-24 -right-24 size-96 rounded-full bg-white/10 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-32 -left-16 size-96 rounded-full bg-violet-400/20 blur-3xl" />

        <div className="relative flex items-center gap-3">
          <BrandMark className="size-10 bg-white/15 from-transparent to-transparent shadow-none ring-1 ring-white/25" />
          <span className="text-xl font-semibold">{common('appName')}</span>
        </div>

        <div className="relative mt-auto max-w-md space-y-6">
          <h2 className="text-4xl leading-tight font-semibold tracking-tight">
            {t('brandHeadline')}
          </h2>
          <p className="text-lg text-indigo-100">{t('brandText')}</p>
          <ul className="space-y-3">
            {FEATURES.map(({ key, icon: Icon }) => (
              <li key={key} className="flex items-center gap-3 text-indigo-50">
                <span className="flex size-8 items-center justify-center rounded-lg bg-white/10 ring-1 ring-white/20">
                  <Icon className="size-4" />
                </span>
                {t(`features.${key}`)}
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="flex flex-col p-6 md:p-10">
        <div className="flex items-center justify-between gap-2 lg:justify-end">
          <div className="flex items-center gap-2 lg:hidden">
            <BrandMark />
            <span className="font-semibold">{common('appName')}</span>
          </div>
          <div className="flex items-center gap-1">
            <LanguageSwitcher />
            <ThemeToggle />
          </div>
        </div>

        <div className="flex flex-1 items-center justify-center">
          <div className="w-full max-w-sm space-y-8">
            <div className="space-y-2">
              <h1 className="text-3xl font-semibold tracking-tight">
                {t('title')}
              </h1>
              <p className="text-muted-foreground">{t('subtitle')}</p>
            </div>
            {/* Reads ?next= from the URL, so it renders at request time. */}
            <Suspense>
              <LoginForm />
            </Suspense>
          </div>
        </div>
      </section>
    </main>
  );
}
