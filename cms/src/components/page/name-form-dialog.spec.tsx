import { fireEvent, screen, waitFor } from '@testing-library/react';
import { toast } from 'sonner';
import { describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { NameFormDialog, type NameFormState } from './name-form-dialog';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

type Action = (
  previous: NameFormState,
  form: FormData,
) => Promise<NameFormState>;

function renderDialog(action: Action, current?: string) {
  const onOpenChange = vi.fn();
  renderWithIntl(
    <NameFormDialog
      namespace="units.form"
      action={action}
      hidden={{ contractId: 'contract-1' }}
      current={current}
      maxLength={60}
      open
      onOpenChange={onOpenChange}
    />,
  );
  return { onOpenChange, input: screen.getByLabelText('Nombre') };
}

const submit = (name: string) =>
  fireEvent.click(screen.getByRole('button', { name }));

describe('NameFormDialog', () => {
  it('posts the name with the locale and hidden fields, then closes', async () => {
    const action = vi.fn<Action>(async () => ({ saved: true }));
    const { onOpenChange, input } = renderDialog(action);

    fireEvent.change(input, { target: { value: 'Apt 4B' } });
    submit('Crear unidad');

    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
    const form = action.mock.calls[0]![1];
    expect(Object.fromEntries(form)).toEqual({
      locale: 'es',
      contractId: 'contract-1',
      name: 'Apt 4B',
    });
    expect(toast.success).toHaveBeenCalledWith('Unidad creada.');
  });

  it('shows a taken name under the field and keeps what was typed', async () => {
    const action = vi.fn<Action>(async () => ({
      error: 'taken',
      value: 'Apt 4B',
    }));
    const { onOpenChange, input } = renderDialog(action);

    fireEvent.change(input, { target: { value: 'Apt 4B' } });
    submit('Crear unidad');

    expect(
      await screen.findByText(
        'Ya hay una unidad con ese nombre en este contrato.',
      ),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Nombre')).toHaveValue('Apt 4B');
    expect(screen.getByLabelText('Nombre')).toHaveAttribute(
      'aria-invalid',
      'true',
    );
    expect(onOpenChange).not.toHaveBeenCalled();
  });

  it('shows other errors above the form', async () => {
    const action = vi.fn<Action>(async () => ({ error: 'unavailable' }));
    renderDialog(action);

    fireEvent.change(screen.getByLabelText('Nombre'), {
      target: { value: 'Apt 4B' },
    });
    submit('Crear unidad');

    expect(
      await screen.findByText('No se pudo guardar. Intenta de nuevo.'),
    ).toBeInTheDocument();
  });

  it('starts from the current name when renaming', () => {
    const { input } = renderDialog(vi.fn<Action>(), 'Apt 4B');

    expect(screen.getByText('Renombrar unidad')).toBeInTheDocument();
    expect(input).toHaveValue('Apt 4B');
    expect(screen.getByRole('button', { name: 'Guardar' })).toBeInTheDocument();
  });
});
