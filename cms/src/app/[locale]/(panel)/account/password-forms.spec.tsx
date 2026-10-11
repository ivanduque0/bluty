import { fireEvent, screen, waitFor } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { setCmsUserPassword } from '../cms-users/actions';
import { SetPasswordDialog } from '../cms-users/set-password-dialog';
import { changeOwnPassword } from './actions';
import { ChangePasswordForm } from './change-password-form';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({ changeOwnPassword: vi.fn() }));
vi.mock('../cms-users/actions', () => ({ setCmsUserPassword: vi.fn() }));

beforeEach(() => vi.clearAllMocks());

const typeInto = (label: string, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });

describe('ChangePasswordForm', () => {
  it('asks for the current password and the new one twice', async () => {
    vi.mocked(changeOwnPassword).mockResolvedValue({ saved: true });
    renderWithIntl(<ChangePasswordForm />);

    typeInto('Contraseña actual', 'my-old-password');
    typeInto('Nueva contraseña', 'a-brand-new-password');
    typeInto('Repite la contraseña', 'a-brand-new-password');
    fireEvent.click(screen.getByRole('button', { name: 'Cambiar contraseña' }));

    await waitFor(() => expect(changeOwnPassword).toHaveBeenCalled());
    const form = vi.mocked(changeOwnPassword).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      currentPassword: 'my-old-password',
      newPassword: 'a-brand-new-password',
      confirmation: 'a-brand-new-password',
    });
    // Saved: the fields are emptied.
    await waitFor(() =>
      expect(screen.getByLabelText('Contraseña actual')).toHaveValue(''),
    );
  });

  it('shows or hides the new password and its repetition together', () => {
    renderWithIntl(<ChangePasswordForm />);
    const typeOf = (label: string) =>
      screen.getByLabelText(label).getAttribute('type');

    // Each input has the switch next to it; either one flips both.
    const [, nextToRepetition] = screen.getAllByRole('button', {
      name: 'Mostrar contraseña',
    });
    fireEvent.click(nextToRepetition!);

    expect(typeOf('Nueva contraseña')).toBe('text');
    expect(typeOf('Repite la contraseña')).toBe('text');
    expect(typeOf('Contraseña actual')).toBe('password');
  });

  it('marks a wrong current password, keeping what was typed', async () => {
    vi.mocked(changeOwnPassword).mockResolvedValue({ wrongCurrent: true });
    renderWithIntl(<ChangePasswordForm />);

    typeInto('Contraseña actual', 'not-my-password');
    typeInto('Nueva contraseña', 'a-brand-new-password');
    typeInto('Repite la contraseña', 'a-brand-new-password');
    fireEvent.click(screen.getByRole('button', { name: 'Cambiar contraseña' }));

    expect(
      await screen.findByText('La contraseña actual no es correcta.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Nueva contraseña')).toHaveValue(
      'a-brand-new-password',
    );
  });
});

describe('SetPasswordDialog', () => {
  const renderDialog = () => {
    const onOpenChange = vi.fn();
    renderWithIntl(
      <SetPasswordDialog
        user={{ id: 'u2', fullName: 'Luis Pérez' }}
        open
        onOpenChange={onOpenChange}
      />,
    );
    return onOpenChange;
  };

  it('needs only the new password, and generating one fills both fields', async () => {
    vi.mocked(setCmsUserPassword).mockResolvedValue({ saved: true });
    const onOpenChange = renderDialog();

    expect(screen.queryByLabelText('Contraseña actual')).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: /Generar una/ }));
    const password = (
      screen.getByLabelText('Nueva contraseña') as HTMLInputElement
    ).value;
    expect(screen.getByLabelText('Repite la contraseña')).toHaveValue(password);
    fireEvent.click(screen.getByRole('button', { name: 'Cambiar contraseña' }));

    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
    const form = vi.mocked(setCmsUserPassword).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      id: 'u2',
      newPassword: password,
      confirmation: password,
    });
  });

  it('shows a repetition that differs under its field', async () => {
    vi.mocked(setCmsUserPassword).mockResolvedValue({ problem: 'mismatch' });
    const onOpenChange = renderDialog();

    typeInto('Nueva contraseña', 'set-by-the-admin-123');
    typeInto('Repite la contraseña', 'set-by-the-admin-124');
    fireEvent.click(screen.getByRole('button', { name: 'Cambiar contraseña' }));

    expect(
      await screen.findByText('Las contraseñas no coinciden.'),
    ).toBeInTheDocument();
    expect(onOpenChange).not.toHaveBeenCalled();
  });
});
