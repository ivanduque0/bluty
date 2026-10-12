/** Ports and the seeded admin shared by playwright.config.ts and the tests. */
export const E2E = {
  // Not 3000/3001: the dev servers may be running.
  apiPort: 3100,
  cmsPort: 3101,
  admin: {
    email: 'admin@e2e.test',
    password: 'e2e-admin-password-123',
  },
  /** Where the logged-in admin's cookies are saved by auth.setup.ts. */
  adminState: 'e2e/.auth/admin.json',
} as const;
