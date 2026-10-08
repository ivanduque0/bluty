import { ArgumentsHost, ExceptionFilter, HttpStatus } from '@nestjs/common';
import type { Response } from 'express';
import type { DomainError } from '../domain/domain-error.js';

export type DomainErrorType = abstract new (...args: never[]) => DomainError;

/**
 * Base for each feature's error filter: translates domain errors into
 * `{ statusCode, code, message }` using the feature's own status map.
 */
export abstract class DomainErrorFilter implements ExceptionFilter<DomainError> {
  protected abstract readonly statuses: ReadonlyMap<
    DomainErrorType,
    HttpStatus
  >;

  catch(error: DomainError, host: ArgumentsHost): void {
    const status =
      [...this.statuses].find(([type]) => error instanceof type)?.[1] ??
      HttpStatus.UNPROCESSABLE_ENTITY;

    host
      .switchToHttp()
      .getResponse<Response>()
      .status(status)
      .json({ statusCode: status, code: error.code, message: error.message });
  }
}
