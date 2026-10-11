import { Suspense } from 'react';
import { AppSidebar } from '@/components/layout/app-sidebar';
import { LanguageSwitcher } from '@/components/layout/language-switcher';
import { SuperAdminNav } from '@/components/layout/super-admin-nav';
import { ThemeToggle } from '@/components/layout/theme-toggle';
import { UserMenu } from '@/components/layout/user-menu';
import { Separator } from '@/components/ui/separator';
import {
  SidebarInset,
  SidebarProvider,
  SidebarTrigger,
} from '@/components/ui/sidebar';
import { Skeleton } from '@/components/ui/skeleton';

/**
 * Shell of every logged-in page. It doesn't read the session itself, so it prerenders and
 * shows instantly; the user menu streams in (the proxy already sent logged-out users away).
 */
export default function PanelLayout({ children }: LayoutProps<'/[locale]'>) {
  return (
    <SidebarProvider>
      <AppSidebar
        footer={
          <Suspense fallback={<Skeleton className="h-12 w-full" />}>
            <UserMenu />
          </Suspense>
        }
        // Only super admins see it; nothing shows while the role loads.
        technical={
          <Suspense fallback={null}>
            <SuperAdminNav />
          </Suspense>
        }
      />
      <SidebarInset>
        <header className="bg-background/80 sticky top-0 z-10 flex h-14 shrink-0 items-center gap-2 border-b px-4 backdrop-blur">
          <SidebarTrigger className="-ml-1" />
          <Separator orientation="vertical" className="mr-2 h-4" />
          <div className="ml-auto flex items-center gap-1">
            <LanguageSwitcher />
            <ThemeToggle />
          </div>
        </header>
        <main className="mx-auto w-full max-w-7xl flex-1 p-4 md:p-8">
          {children}
        </main>
      </SidebarInset>
    </SidebarProvider>
  );
}
