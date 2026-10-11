import { DoorOpenIcon } from 'lucide-react';
import { cn } from '@/lib/utils';

/** The Bluty logo: an indigo-to-violet tile with an open door. */
export function BrandMark({ className }: { className?: string }) {
  return (
    <div
      className={cn(
        'flex size-8 shrink-0 items-center justify-center rounded-lg bg-gradient-to-br from-indigo-500 to-violet-600 text-white shadow-sm shadow-indigo-500/30',
        className,
      )}
    >
      <DoorOpenIcon className="size-[55%]" />
    </div>
  );
}
