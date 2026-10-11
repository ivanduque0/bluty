import { vi } from 'vitest';
import type { Api } from '@/lib/api/server-api';

type Call = { data?: unknown; error?: unknown; response: Response };

/** An openapi-fetch result: `data` on 2xx, `error` otherwise. */
export function reply(status: number, body?: unknown): Call {
  const response = new Response(null, { status });
  return response.ok ? { data: body, response } : { error: body, response };
}

/** An API client whose every method answers with `result` (or throws, for a network error). */
export function fakeApi(result: Call | Error) {
  const method = () =>
    vi.fn(() =>
      result instanceof Error
        ? Promise.reject(result)
        : Promise.resolve(result),
    );
  const api = {
    GET: method(),
    POST: method(),
    PUT: method(),
    PATCH: method(),
    DELETE: method(),
  };
  return api as unknown as Api & typeof api;
}

/** A FormData from plain fields, as a <form> would submit it. */
export function formData(fields: Record<string, string>): FormData {
  const form = new FormData();
  for (const [name, value] of Object.entries(fields)) form.set(name, value);
  return form;
}
