/** Error codes from the API (DomainErrorResponseDto) plus the CMS's own fallbacks. */
export type ApiErrorCode = string;

export interface ApiErrorBody {
  code?: string;
  message?: string | string[];
}

/** Thrown by unwrap() for any non-2xx answer other than 401. */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: ApiErrorCode,
    message: string,
  ) {
    super(message);
  }

  static from(status: number, body: unknown): ApiError {
    const { code, message } = (body ?? {}) as ApiErrorBody;
    return new ApiError(
      status,
      code ?? (status === 400 ? 'VALIDATION_FAILED' : `HTTP_${status}`),
      Array.isArray(message)
        ? message.join('; ')
        : (message ?? `HTTP ${status}`),
    );
  }
}
