import { Catch, HttpStatus } from '@nestjs/common';
import { DomainError } from '../../shared/domain/domain-error.js';
import {
  DomainErrorFilter,
  type DomainErrorType,
} from '../../shared/http/domain-error.filter.js';
import {
  CmsAccountNotFoundError,
  InvalidCredentialsError,
  InvalidRefreshTokenError,
  RefreshTokenJustRotatedError,
} from '../domain/cms-auth-errors.js';

@Catch(DomainError)
export class CmsAuthErrorFilter extends DomainErrorFilter {
  protected readonly statuses = new Map<DomainErrorType, HttpStatus>([
    [InvalidCredentialsError, HttpStatus.UNAUTHORIZED],
    [InvalidRefreshTokenError, HttpStatus.UNAUTHORIZED],
    [RefreshTokenJustRotatedError, HttpStatus.UNAUTHORIZED],
    [CmsAccountNotFoundError, HttpStatus.NOT_FOUND],
  ]);
}
