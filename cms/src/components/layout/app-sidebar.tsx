'use client';

import { Building2Icon, DoorClosedIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { Suspense, type ReactNode } from 'react';
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarRail,
} from '@/components/ui/sidebar';
import { Link, usePathname } from '@/i18n/navigation';
import { BrandMark } from './brand-mark';

const NAV = [
  { href: '/contracts', key: 'contracts', icon: Building2Icon },
  { href: '/units', key: 'units', icon: DoorClosedIcon },
] as const;

/** Navigation. The footer (the logged-in user) is rendered on the server and passed in. */
export function AppSidebar({ footer }: { footer: ReactNode }) {
  const t = useTranslations();

  return (
    <Sidebar collapsible="icon">
      <SidebarHeader>
        <SidebarMenu>
          <SidebarMenuItem>
            <SidebarMenuButton size="lg" asChild>
              <Link href="/contracts">
                <BrandMark />
                <div className="grid flex-1 text-left text-sm leading-tight">
                  <span className="font-semibold">{t('common.appName')}</span>
                  <span className="text-muted-foreground text-xs">
                    {t('common.tagline')}
                  </span>
                </div>
              </Link>
            </SidebarMenuButton>
          </SidebarMenuItem>
        </SidebarMenu>
      </SidebarHeader>
      <SidebarContent>
        <SidebarGroup>
          <SidebarGroupLabel>{t('nav.section')}</SidebarGroupLabel>
          <SidebarGroupContent>
            {/* The active item depends on the URL, which isn't known while Next.js
                prerenders routes with params: the shell shows the menu without it. */}
            <Suspense fallback={<NavMenu pathname="" />}>
              <RoutedNavMenu />
            </Suspense>
          </SidebarGroupContent>
        </SidebarGroup>
      </SidebarContent>
      <SidebarFooter>{footer}</SidebarFooter>
      <SidebarRail />
    </Sidebar>
  );
}

function RoutedNavMenu() {
  return <NavMenu pathname={usePathname()} />;
}

function NavMenu({ pathname }: { pathname: string }) {
  const t = useTranslations();

  return (
    <SidebarMenu>
      {NAV.map(({ href, key, icon: Icon }) => (
        <SidebarMenuItem key={href}>
          <SidebarMenuButton
            asChild
            isActive={pathname.startsWith(href)}
            tooltip={t(`nav.${key}`)}
          >
            <Link href={href}>
              <Icon />
              <span>{t(`nav.${key}`)}</span>
            </Link>
          </SidebarMenuButton>
        </SidebarMenuItem>
      ))}
    </SidebarMenu>
  );
}
