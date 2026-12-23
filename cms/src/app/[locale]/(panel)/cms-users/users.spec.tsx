import { fireEvent, screen, waitFor } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { createCmsUser } from './actions';
import { CreateUserDialog } from './create-user-dialog';
import { UsersList } from './users-list';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./actions', () => ({
  createCmsUser: vi.fn(),
  deleteCmsUser: vi.fn(),
}));

const users = [
  {
    id: 'me',
    email: 'ana@bluty.dev',
    fullName: 'Ana Ruiz',
    role: 'super_admin' as const,
    createdAt: '2026-01-10T00:00:00Z',
  },
  {
    id: 'u2',
    email: 'luis@bluty.dev',
    fullName: 'Luis Pérez',
    role: 'staff' as const,
    createdAt: '2026-02-10T00:00:00Z',
  },
];

beforeEach(() => vi.clearAllMocks());

describe('UsersList', () => {
  it('lets a super admin create users and delete anyone but themselves', () => {
    renderWithIntl(<UsersList users={users} currentUserId="me" canManage />);

    expect(
      screen.getByRole('button', { name: /Nuevo usuario/ }),
    ).toBeInTheDocument();
    expect(screen.getByText('Tú')).toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'Acciones de «Ana Ruiz»' }),
    ).toBeNull();
    expect(
      screen.getByRole('button', { name: 'Acciones de «Luis Pérez»' }),
    ).toBeInTheDocument();
  });

  it('filters by name or email, ignoring accents and case', () => {
    renderWithIntl(<UsersList users={users} currentUserId="me" canManage />);

    fireEvent.change(screen.getByLabelText('Buscar por nombre o correo…'), {
      target: { value: 'PEREZ' },
    });

    expect(screen.getByText('Luis Pérez')).toBeInTheDocument();
    expect(screen.queryByText('Ana Ruiz')).toBeNull();
    expect(screen.getByText('1 usuario')).toBeInTheDocument();
  });

  it('shows staff the list read-only', () => {
    renderWithIntl(
      <UsersList users={users} currentUserId="u2" canManage={false} />,
    );

    expect(screen.queryByRole('button', { name: /Nuevo usuario/ })).toBeNull();
    expect(screen.queryByRole('button', { name: /Acciones de/ })).toBeNull();
    expect(
      screen.getByText(
        'Solo los superadministradores pueden crear o eliminar usuarios.',
      ),
    ).toBeInTheDocument();
  });
});

describe('CreateUserDialog', () => {
  function openAndFill() {
    renderWithIntl(<CreateUserDialog trigger={<button>Abrir</button>} />);
    fireEvent.click(screen.getByRole('button', { name: 'Abrir' }));
    fireEvent.change(screen.getByLabelText('Nombre completo'), {
      target: { value: 'Luis Pérez' },
    });
    fireEvent.change(screen.getByLabelText('Correo electrónico'), {
      target: { value: 'luis@bluty.dev' },
    });
  }

  it('generates a password, shows it, and sends it with the form', async () => {
    vi.mocked(createCmsUser).mockResolvedValue({ saved: true });
    openAndFill();

    fireEvent.click(screen.getByRole('button', { name: /Generar una/ }));
    const password = screen.getByLabelText('Contraseña inicial');
    expect(password).toHaveAttribute('type', 'text');
    expect((password as HTMLInputElement).value).toMatch(/^[A-Za-z2-9]{16}$/);
    fireEvent.click(screen.getByRole('button', { name: 'Crear usuario' }));

    await waitFor(() => expect(createCmsUser).toHaveBeenCalled());
    const form = vi.mocked(createCmsUser).mock.calls[0]![1];
    expect(Object.fromEntries(form)).toMatchObject({
      fullName: 'Luis Pérez',
      email: 'luis@bluty.dev',
      role: 'staff',
      password: (password as HTMLInputElement).value,
    });
  });

  it('shows a taken email under its field, keeping what was typed', async () => {
    vi.mocked(createCmsUser).mockResolvedValue({ emailTaken: true });
    openAndFill();
    fireEvent.change(screen.getByLabelText('Contraseña inicial'), {
      target: { value: 'a-long-initial-password' },
    });

    fireEvent.click(screen.getByRole('button', { name: 'Crear usuario' }));

    expect(
      await screen.findByText(/Ese correo ya pertenece a una cuenta del CMS/),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Correo electrónico')).toHaveValue(
      'luis@bluty.dev',
    );
  });

  it('creates a technician, still one after a failed save', async () => {
    vi.mocked(createCmsUser).mockResolvedValue({ emailTaken: true });
    renderWithIntl(<CreateUserDialog trigger={<button>Abrir</button>} />);
    fireEvent.click(screen.getByRole('button', { name: 'Abrir' }));
    fireEvent.click(screen.getByRole('radio', { name: /Técnico/ }));
    const submit = () =>
      fireEvent.submit(
        screen.getByRole('button', { name: 'Crear usuario' }).closest('form')!,
      );

    submit();
    await screen.findByText(/correo/i, { selector: '[data-slot=field-error]' });
    submit();

    await waitFor(() => expect(createCmsUser).toHaveBeenCalledTimes(2));
    for (const [, form] of vi.mocked(createCmsUser).mock.calls) {
      expect(form.get('role')).toBe('technician');
    }
    expect(screen.getByRole('radio', { name: /Técnico/ })).toBeChecked();
  });
});
