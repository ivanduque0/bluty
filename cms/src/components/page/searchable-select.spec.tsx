import { fireEvent, render, screen } from '@testing-library/react';
import { useState } from 'react';
import { describe, expect, it } from 'vitest';
import { SearchableSelect, type SelectOption } from './searchable-select';

const OPTIONS: SelectOption[] = [
  { value: 'bog', label: 'Bogotá', hint: 'UTC−05:00', group: 'America' },
  { value: 'ccs', label: 'Caracas', hint: 'UTC−04:00', group: 'America' },
  { value: 'mad', label: 'Madrid', hint: 'UTC+02:00', group: 'Europe' },
];

/** Controlled, as the app uses it. */
function Picker() {
  const [value, setValue] = useState('ccs');
  return (
    <form>
      <SearchableSelect
        id="zone"
        name="zone"
        value={value}
        onChange={setValue}
        options={OPTIONS}
        searchPlaceholder="Search…"
        emptyText="Nothing matches."
      />
    </form>
  );
}

const open = () => fireEvent.click(screen.getByRole('combobox'));
const search = () => screen.getByPlaceholderText('Search…');
const options = () =>
  screen.getAllByRole('option').map((option) => option.textContent);

describe('SearchableSelect', () => {
  it('shows the choice and submits it under its name', () => {
    const { container } = render(<Picker />);

    expect(screen.getByRole('combobox')).toHaveTextContent('Caracas');
    expect(container.querySelector('input[name="zone"]')).toHaveValue('ccs');
  });

  it('lists every option under its group, marking the current one', () => {
    render(<Picker />);
    open();

    expect(options()).toHaveLength(3);
    expect(screen.getByText('Europe')).toBeInTheDocument();
    expect(screen.getByRole('option', { selected: true })).toHaveTextContent(
      'Caracas',
    );
  });

  it('filters ignoring accents and case, also by hint and group', () => {
    render(<Picker />);
    open();

    fireEvent.change(search(), { target: { value: 'BOGOTA' } });
    expect(options()).toEqual([expect.stringContaining('Bogotá')]);

    fireEvent.change(search(), { target: { value: '+02' } });
    expect(options()).toEqual([expect.stringContaining('Madrid')]);

    fireEvent.change(search(), { target: { value: 'europe' } });
    expect(options()).toEqual([expect.stringContaining('Madrid')]);

    fireEvent.change(search(), { target: { value: 'tokyo' } });
    expect(screen.queryAllByRole('option')).toHaveLength(0);
    expect(screen.getByText('Nothing matches.')).toBeInTheDocument();
  });

  it('chooses with the arrow keys and Enter, without submitting the form', () => {
    const { container } = render(<Picker />);
    open();

    // Opens on the current choice (Caracas); one down is Madrid.
    fireEvent.keyDown(search(), { key: 'ArrowDown' });
    // fireEvent returns false when the default action (submitting) was cancelled.
    const defaultAllowed = fireEvent.keyDown(search(), { key: 'Enter' });

    expect(defaultAllowed).toBe(false);
    expect(screen.getByRole('combobox')).toHaveTextContent('Madrid');
    expect(container.querySelector('input[name="zone"]')).toHaveValue('mad');
  });

  it('chooses with a click and closes', () => {
    render(<Picker />);
    open();

    fireEvent.click(screen.getByRole('option', { name: /Bogotá/ }));

    expect(screen.getByRole('combobox')).toHaveTextContent('Bogotá');
    expect(screen.queryByRole('listbox')).not.toBeInTheDocument();
  });
});
