import type { Metadata } from 'next';
import { getTranslations } from 'next-intl/server';
import { Suspense } from 'react';
import { PageHeader } from '@/components/page/page-header';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import { Skeleton } from '@/components/ui/skeleton';
import { currentUser } from '@/lib/auth/current-user';
import { ChangePasswordForm } from './change-password-form';

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations('account');
  return { title: t('title') };
}

/** Your own account: who you are, and your password. */
export default async function AccountPage() {
  const t = await getTranslations('account');

  return (
    <>
      <PageHeader title={t('title')} description={t('description')} />
      <div className="grid items-start gap-4 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>{t('profile')}</CardTitle>
          </CardHeader>
          <CardContent>
            <Suspense fallback={<Skeleton className="h-24 w-full" />}>
              <Profile />
            </Suspense>
          </CardContent>
        </Card>
        <Card>
          <CardHeader>
            <CardTitle>{t('password.title')}</CardTitle>
            <CardDescription>{t('password.description')}</CardDescription>
          </CardHeader>
          <CardContent>
            <ChangePasswordForm />
          </CardContent>
        </Card>
      </div>
    </>
  );
}

/** Reads the session: rendered inside <Suspense>. */
async function Profile() {
  const me = await currentUser();
  const t = await getTranslations();

  return (
    <dl className="divide-y text-sm">
      {[
        [t('account.name'), me.fullName],
        [t('account.email'), me.email],
        [t('account.role'), t(`roles.${me.role}`)],
      ].map(([label, value]) => (
        <div key={label} className="flex gap-3 py-2.5 first:pt-0 last:pb-0">
          <dt className="text-muted-foreground w-36 shrink-0">{label}</dt>
          <dd className="min-w-0 break-words">{value}</dd>
        </div>
      ))}
    </dl>
  );
}
