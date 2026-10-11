import { fileURLToPath } from 'node:url';
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vitest/config';

export default defineConfig({
  plugins: [react()],
  // fileURLToPath, not URL.pathname: the latter keeps spaces in the path as %20.
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
      // Tests run outside a React Server environment, where this guard always throws.
      'server-only': fileURLToPath(
        new URL('./src/test/server-only.ts', import.meta.url),
      ),
    },
  },
  test: {
    environment: 'jsdom',
    include: ['src/**/*.spec.{ts,tsx}'],
    setupFiles: ['./vitest.setup.ts'],
    // next-intl imports "next/navigation" without an extension, which Node's ESM
    // resolution rejects; bundling it through Vite resolves it as Next.js does.
    server: { deps: { inline: ['next-intl'] } },
  },
});
