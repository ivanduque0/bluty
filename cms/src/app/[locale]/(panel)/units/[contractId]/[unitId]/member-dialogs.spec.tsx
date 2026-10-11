import { fireEvent, screen, waitFor } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { Button } from '@/components/ui/button';
import { renderWithIntl } from '@/test/render';
import { addMember, lookupPhone } from './member-actions';
import {
  AddMemberDialog,
  ChangeRoleDialog,
  type RoleUsage,
} from './member-dialogs';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./member-actions', () => ({
  lookupPhone: vi.fn(),
  addMember: vi.fn(),
  changeRole: vi.fn(),
}));

const ids = { contractId: 'contract-1', unitId: 'unit-1' };
const usage: RoleUsage = {
  primary: { used: 2, max: 2 },
  secondary: { used: 1, max: 2 },
  employee: { used: 0, max: 2 },
};

function openAddDialog() {
  renderWithIntl(
    <AddMemberDialog ids={ids} usage={usage} trigger={<Button>Open</Button>} />,
  );
  fireEvent.click(screen.getByRole('button', { name: 'Open' }));
}

function searchPhone(phone: string) {
  fireEvent.change(screen.getByLabelText('Teléfono'), {
    target: { value: phone },
  });
  fireEvent.click(screen.getByRole('button', { name: 'Continuar' }));
}

const role = (name: RegExp) => screen.getByRole('radio', { name });

beforeEach(() => vi.clearAllMocks());

describe('AddMemberDialog', () => {
  it('asks for a name when the phone has no account, then adds the person', async () => {
    vi.mocked(lookupPhone).mockResolvedValue({
      lookup: {
        phone: '+584121234567',
        existingUserName: null,
        alreadyInUnit: false,
      },
    });
    vi.mocked(addMember).mockResolvedValue({ saved: true });
    openAddDialog();

    searchPhone('0412-123-4567');

    expect(await screen.findByText('Cuenta nueva')).toBeInTheDocument();
    expect(screen.getByText('+584121234567')).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText('Nombre completo'), {
      target: { value: 'Luis Pérez' },
    });
    fireEvent.click(screen.getByRole('button', { name: 'Agregar' }));

    await waitFor(() => expect(addMember).toHaveBeenCalled());
    const form = vi.mocked(addMember).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      phone: '+584121234567',
      fullName: 'Luis Pérez',
      // Primary is full, so the first role with room is preselected.
      role: 'secondary',
      contractId: 'contract-1',
      unitId: 'unit-1',
    });
    // Saved: the dialog closes.
    await waitFor(() =>
      expect(screen.queryByRole('dialog')).not.toBeInTheDocument(),
    );
  });

  it('shows the existing account instead of asking for a name', async () => {
    vi.mocked(lookupPhone).mockResolvedValue({
      lookup: {
        phone: '+584121234567',
        existingUserName: 'María Gómez',
        alreadyInUnit: false,
      },
    });
    openAddDialog();

    searchPhone('0412-123-4567');

    expect(await screen.findByText('María Gómez')).toBeInTheDocument();
    expect(screen.queryByLabelText('Nombre completo')).not.toBeInTheDocument();
  });

  it('stops at the phone when the person is already in the unit', async () => {
    vi.mocked(lookupPhone).mockResolvedValue({
      lookup: {
        phone: '+584121234567',
        existingUserName: 'María Gómez',
        alreadyInUnit: true,
      },
    });
    openAddDialog();

    searchPhone('0412-123-4567');

    expect(
      await screen.findByText('Esta persona ya es miembro de la unidad.'),
    ).toBeInTheDocument();
    expect(screen.queryByRole('radio')).not.toBeInTheDocument();
  });

  it('shows an invalid phone under the field', async () => {
    vi.mocked(lookupPhone).mockResolvedValue({ error: 'invalid_phone' });
    openAddDialog();

    searchPhone('12');

    expect(
      await screen.findByText('Ese número no es válido.'),
    ).toBeInTheDocument();
  });

  it("disables full roles and keeps what was typed when the API says it's full", async () => {
    vi.mocked(lookupPhone).mockResolvedValue({
      lookup: {
        phone: '+584121234567',
        existingUserName: null,
        alreadyInUnit: false,
      },
    });
    vi.mocked(addMember).mockResolvedValue({ error: 'limit' });
    openAddDialog();
    searchPhone('0412-123-4567');
    await screen.findByText('Cuenta nueva');

    expect(role(/Principal/)).toBeDisabled();
    expect(role(/Secundario/)).toBeEnabled();
    fireEvent.change(screen.getByLabelText('Nombre completo'), {
      target: { value: 'Luis Pérez' },
    });
    fireEvent.click(screen.getByRole('button', { name: 'Agregar' }));

    expect(
      await screen.findByText('Ese rol ya no tiene cupo en la unidad.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Nombre completo')).toHaveValue('Luis Pérez');
  });
});

describe('ChangeRoleDialog', () => {
  it('lets a member keep their own full role, but not move to another full one', () => {
    renderWithIntl(
      <ChangeRoleDialog
        ids={ids}
        membershipId="m-1"
        name="María Gómez"
        current="primary"
        usage={{ ...usage, employee: { used: 2, max: 2 } }}
        open
        onOpenChange={vi.fn()}
      />,
    );

    expect(role(/Principal/)).toBeChecked();
    expect(role(/Principal/)).toBeEnabled();
    expect(role(/Empleado/)).toBeDisabled();
    // Nothing changed yet.
    expect(screen.getByRole('button', { name: 'Guardar' })).toBeDisabled();
    fireEvent.click(role(/Secundario/));
    expect(screen.getByRole('button', { name: 'Guardar' })).toBeEnabled();
  });
});
