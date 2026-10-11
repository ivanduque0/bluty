import { render, type RenderOptions } from '@testing-library/react';
import { NextIntlClientProvider } from 'next-intl';
import type { ReactElement } from 'react';
import messages from '../../messages/es.json';

/** Renders inside the Spanish translations, as the panel does by default. */
export function renderWithIntl(ui: ReactElement, options?: RenderOptions) {
  return render(
    <NextIntlClientProvider
      locale="es"
      messages={messages}
      timeZone="America/Caracas"
    >
      {ui}
    </NextIntlClientProvider>,
    options,
  );
}
