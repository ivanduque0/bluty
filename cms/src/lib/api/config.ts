/** Base URL of the Bluty API, as seen from the Next.js server (never from the browser). */
export function apiUrl(): string {
  return process.env.API_URL ?? 'http://localhost:3000';
}
