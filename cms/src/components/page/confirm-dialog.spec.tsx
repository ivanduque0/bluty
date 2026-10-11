import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { ConfirmDialog } from './confirm-dialog';

function renderDialog(onConfirm: () => Promise<boolean>) {
  const onOpenChange = vi.fn();
  render(
    <ConfirmDialog
      title="Delete “Apt 4B”?"
      description="Its members lose access."
      confirmLabel="Delete unit"
      pendingLabel="Deleting…"
      cancelLabel="Cancel"
      onConfirm={onConfirm}
      open
      onOpenChange={onOpenChange}
    />,
  );
  return onOpenChange;
}

describe('ConfirmDialog', () => {
  it('closes once the action worked', async () => {
    const onConfirm = vi.fn(async () => true);
    const onOpenChange = renderDialog(onConfirm);

    fireEvent.click(screen.getByRole('button', { name: 'Delete unit' }));

    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
    expect(onConfirm).toHaveBeenCalledTimes(1);
  });

  it('stays open, disabled, while the action runs', async () => {
    let finish!: (done: boolean) => void;
    const onOpenChange = renderDialog(
      () => new Promise((resolve) => (finish = resolve)),
    );

    fireEvent.click(screen.getByRole('button', { name: 'Delete unit' }));

    const pending = await screen.findByRole('button', { name: 'Deleting…' });
    expect(pending).toBeDisabled();
    expect(screen.getByRole('button', { name: 'Cancel' })).toBeDisabled();
    expect(onOpenChange).not.toHaveBeenCalled();
    finish(true);
    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
  });

  it('stays open when the action failed, so the user can retry', async () => {
    const onConfirm = vi.fn(async () => false);
    const onOpenChange = renderDialog(onConfirm);

    fireEvent.click(screen.getByRole('button', { name: 'Delete unit' }));

    await waitFor(() =>
      expect(screen.getByRole('button', { name: 'Delete unit' })).toBeEnabled(),
    );
    expect(onConfirm).toHaveBeenCalledTimes(1);
    expect(onOpenChange).not.toHaveBeenCalled();
  });
});
