import { ChevronsUpDownIcon, KeyRoundIcon, LogOutIcon } from 'lucide-react';
import { getLocale, getTranslations } from 'next-intl/server';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { Avatar, AvatarFallback } from '@/components/ui/avatar';
import {
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
} from '@/components/ui/sidebar';
import { currentUser } from '@/lib/auth/current-user';
import { Link } from '@/i18n/navigation';
import { logout } from '@/lib/auth/auth-actions';

/** The logged-in CMS user and the logout button. Reads the session: render inside <Suspense>. */
export async function UserMenu() {
  // Session first: next-intl reads the current time, which is only allowed at request time.
  const me = await currentUser();
  const [t, locale] = await Promise.all([getTranslations(), getLocale()]);

  return (
    <SidebarMenu>
      <SidebarMenuItem>
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <SidebarMenuButton size="lg">
              <Avatar className="size-8 rounded-lg">
                <AvatarFallback className="bg-accent text-accent-foreground rounded-lg text-xs font-semibold">
                  {initials(me.fullName)}
                </AvatarFallback>
              </Avatar>
              <div className="grid flex-1 text-left text-sm leading-tight">
                <span className="truncate font-medium">{me.fullName}</span>
                <span className="text-muted-foreground truncate text-xs">
                  {t(`roles.${me.role}`)}
                </span>
              </div>
              <ChevronsUpDownIcon className="ml-auto size-4" />
            </SidebarMenuButton>
          </DropdownMenuTrigger>
          <DropdownMenuContent side="top" align="start" className="min-w-56">
            <DropdownMenuLabel className="text-muted-foreground truncate font-normal">
              {me.email}
            </DropdownMenuLabel>
            <DropdownMenuSeparator />
            <DropdownMenuItem asChild>
              <Link href="/account">
                <KeyRoundIcon />
                {t('account.menu')}
              </Link>
            </DropdownMenuItem>
            <DropdownMenuSeparator />
            <form action={logout}>
              <input type="hidden" name="locale" value={locale} />
              <DropdownMenuItem asChild>
                <button type="submit" className="w-full">
                  <LogOutIcon />
                  {t('auth.logout')}
                </button>
              </DropdownMenuItem>
            </form>
          </DropdownMenuContent>
        </DropdownMenu>
      </SidebarMenuItem>
    </SidebarMenu>
  );
}

/** "Ana María Ruiz" → "AR". */
function initials(fullName: string): string {
  const words = fullName.trim().split(/\s+/);
  const first = words[0]?.[0] ?? '';
  const last = words.length > 1 ? (words.at(-1)?.[0] ?? '') : '';
  return `${first}${last}`.toUpperCase();
}
