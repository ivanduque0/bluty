'use client';

import { EllipsisIcon, type LucideIcon } from 'lucide-react';
import { Fragment } from 'react';
import { Button } from '@/components/ui/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

export interface RowAction {
  label: string;
  icon: LucideIcon;
  onSelect: () => void;
  /** Shown in red, after a separator. */
  destructive?: boolean;
}

/**
 * The "⋯" menu at the end of a table row. The caller renders the dialogs its items
 * open, controlled, next to this menu.
 */
export function RowActions({
  label,
  actions,
}: {
  /** Accessible name of the button, e.g. "Actions for Apt 4B". */
  label: string;
  actions: RowAction[];
}) {
  return (
    // Not modal: a modal menu would fight the dialog it opens for focus.
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        {/* Above a row link that covers the whole row, if there is one. */}
        <Button
          variant="ghost"
          size="icon-sm"
          className="relative z-10"
          aria-label={label}
        >
          <EllipsisIcon />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end">
        {actions.map(({ label, icon: Icon, onSelect, destructive }, index) => (
          <Fragment key={label}>
            {destructive && index > 0 && <DropdownMenuSeparator />}
            <DropdownMenuItem
              variant={destructive ? 'destructive' : 'default'}
              onSelect={onSelect}
            >
              <Icon />
              {label}
            </DropdownMenuItem>
          </Fragment>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
