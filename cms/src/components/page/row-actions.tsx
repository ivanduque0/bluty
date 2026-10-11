'use client';

import { EllipsisIcon, PencilIcon, Trash2Icon } from 'lucide-react';
import { Button } from '@/components/ui/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

/**
 * The "⋯" menu at the end of a table row: edit and delete. The caller renders the
 * dialogs those open, controlled, next to this menu.
 */
export function RowActions({
  label,
  editLabel,
  deleteLabel,
  onEdit,
  onDelete,
}: {
  /** Accessible name of the button, e.g. "Actions for Apt 4B". */
  label: string;
  editLabel: string;
  deleteLabel: string;
  onEdit: () => void;
  onDelete: () => void;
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
        <DropdownMenuItem onSelect={onEdit}>
          <PencilIcon />
          {editLabel}
        </DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onSelect={onDelete}>
          <Trash2Icon />
          {deleteLabel}
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
