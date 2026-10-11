import { fireEvent, screen, waitFor, within } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { renderWithIntl } from '@/test/render';
import { saveSchedule } from './member-actions';
import { ScheduleDialog } from './schedule-dialog';

vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock('./member-actions', () => ({ saveSchedule: vi.fn() }));

const ids = { contractId: 'c1', unitId: 'u1', membershipId: 'm1' };

function renderEditor(
  schedule: Parameters<typeof ScheduleDialog>[0]['schedule'] = [],
) {
  const onOpenChange = vi.fn();
  renderWithIntl(
    <ScheduleDialog
      ids={ids}
      name="Luis Pérez"
      timezone="America/Caracas"
      schedule={schedule}
      open
      onOpenChange={onOpenChange}
    />,
  );
  return onOpenChange;
}

const save = () =>
  fireEvent.click(screen.getByRole('button', { name: 'Guardar horario' }));
const day = (name: string) =>
  screen.getByText(name, { selector: 'p' }).parentElement!;

beforeEach(() => vi.clearAllMocks());

describe('ScheduleDialog', () => {
  it('starts on "at any time" and saves it as no schedule', async () => {
    vi.mocked(saveSchedule).mockResolvedValue(undefined);
    const onOpenChange = renderEditor();

    expect(screen.getByRole('radio', { name: /A toda hora/ })).toBeChecked();
    save();

    await waitFor(() => expect(onOpenChange).toHaveBeenCalledWith(false));
    expect(saveSchedule).toHaveBeenCalledWith(ids, null, 'es');
  });

  it('offers weekdays 08:00–17:00 when switching to a schedule', async () => {
    vi.mocked(saveSchedule).mockResolvedValue(undefined);
    renderEditor();

    fireEvent.click(
      screen.getByRole('radio', { name: /Solo en estos horarios/ }),
    );
    save();

    await waitFor(() => expect(saveSchedule).toHaveBeenCalled());
    const windows = vi.mocked(saveSchedule).mock.calls[0]![1]!;
    expect(windows.map((w) => w.dayOfWeek)).toEqual([
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
    ]);
    expect(windows[0]).toMatchObject({ start: '08:00', end: '17:00' });
  });

  it('loads the saved schedule and sends midnight as 24:00', async () => {
    vi.mocked(saveSchedule).mockResolvedValue(undefined);
    renderEditor([{ dayOfWeek: 'saturday', start: '20:00', end: '24:00' }]);

    expect(screen.getByRole('radio', { name: /Solo en estos/ })).toBeChecked();
    expect(
      within(day('Sábado')).getByText('Hasta la medianoche'),
    ).toBeInTheDocument();
    expect(within(day('Lunes')).getByText('Sin acceso')).toBeInTheDocument();
    save();

    await waitFor(() =>
      expect(saveSchedule).toHaveBeenCalledWith(
        ids,
        [{ dayOfWeek: 'saturday', start: '20:00', end: '24:00' }],
        'es',
      ),
    );
  });

  it('adds, edits and removes ranges, and marks one that ends the next day', () => {
    renderEditor([{ dayOfWeek: 'friday', start: '08:00', end: '12:00' }]);
    const friday = within(day('Viernes'));

    fireEvent.click(friday.getByRole('button', { name: 'Franja' }));
    fireEvent.change(friday.getByLabelText('Viernes, franja 2: desde'), {
      target: { value: '22:00' },
    });
    fireEvent.change(friday.getByLabelText('Viernes, franja 2: hasta'), {
      target: { value: '06:00' },
    });
    expect(friday.getByText('Termina al día siguiente')).toBeInTheDocument();

    fireEvent.click(
      friday.getByRole('button', { name: 'Quitar la franja 1 del Viernes' }),
    );
    expect(friday.getAllByLabelText(/desde/)).toHaveLength(1);
    expect(friday.getByLabelText('Viernes, franja 1: desde')).toHaveValue(
      '22:00',
    );
  });

  it("copies a day's ranges to every day", () => {
    renderEditor([{ dayOfWeek: 'monday', start: '07:00', end: '09:00' }]);

    fireEvent.click(
      screen.getByRole('button', {
        name: 'Copiar el horario del Lunes a todos los días',
      }),
    );

    expect(
      within(day('Domingo')).getByLabelText('Domingo, franja 1: desde'),
    ).toHaveValue('07:00');
  });

  it("won't save an empty schedule, which would mean any time", () => {
    renderEditor([{ dayOfWeek: 'monday', start: '07:00', end: '09:00' }]);

    fireEvent.click(
      within(day('Lunes')).getByRole('button', { name: /Quitar la franja 1/ }),
    );
    save();

    expect(
      screen.getByText('Agrega al menos una franja, o elige «A toda hora».'),
    ).toBeInTheDocument();
    expect(saveSchedule).not.toHaveBeenCalled();
  });
});
