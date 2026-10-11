'use client';

import {
  Building2Icon,
  CpuIcon,
  DoorClosedIcon,
  HistoryIcon,
  UserCogIcon,
  UsersIcon,
} from 'lucide-react';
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

type NavItem = {
  href: string;
  key: string;
  icon: typeof Building2Icon;
};

const NAV: NavItem[] = [
  { href: '/contracts', key: 'contracts', icon: Building2Icon },
  { href: '/units', key: 'units', icon: DoorClosedIcon },
  { href: '/events', key: 'events', icon: HistoryIcon },
  { href: '/app-users', key: 'appUsers', icon: UsersIcon },
  { href: '/cms-users', key: 'cmsUsers', icon: UserCogIcon },
];

/** Technical sections, for super admins only (see SuperAdminNav). */
const TECHNICAL_NAV: NavItem[] = [
  { href: '/devices', key: 'devices', icon: CpuIcon },
];

/**
 * Navigation. The footer (the logged-in user) and the super-admin group are rendered on
 * the server, which knows the user's role, and passed in.
 */
export function AppSidebar({
  footer,
  technical,
}: {
  footer: ReactNode;
  technical?: ReactNode;
}) {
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
            <RoutedNavMenu items={NAV} />
          </SidebarGroupContent>
        </SidebarGroup>
        {technical}
      </SidebarContent>
      <SidebarFooter>{footer}</SidebarFooter>
      <SidebarRail />
    </Sidebar>
  );
}

/** The technical group: rendered only for super admins, by SuperAdminNav. */
export function TechnicalNavGroup() {
  const t = useTranslations();

  return (
    <SidebarGroup>
      <SidebarGroupLabel>{t('nav.technical')}</SidebarGroupLabel>
      <SidebarGroupContent>
        <RoutedNavMenu items={TECHNICAL_NAV} />
      </SidebarGroupContent>
    </SidebarGroup>
  );
}

/**
 * The active item depends on the URL, which isn't known while Next.js prerenders routes
 * with params: the shell shows the menu without it.
 */
function RoutedNavMenu({ items }: { items: NavItem[] }) {
  return (
    <Suspense fallback={<NavMenu items={items} pathname="" />}>
      <ActiveNavMenu items={items} />
    </Suspense>
  );
}

function ActiveNavMenu({ items }: { items: NavItem[] }) {
  return <NavMenu items={items} pathname={usePathname()} />;
}

function NavMenu({ items, pathname }: { items: NavItem[]; pathname: string }) {
  const t = useTranslations();

  return (
    <SidebarMenu>
      {items.map(({ href, key, icon: Icon }) => (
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
