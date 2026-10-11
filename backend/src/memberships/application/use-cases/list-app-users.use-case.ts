import { Injectable } from '@nestjs/common';
import { decodeAppUserCursor } from '../../domain/app-user-cursor.js';
import { InvalidAppUserCursorError } from '../../domain/membership-errors.js';
import {
  AppUserDirectory,
  type AppUserFilters,
  type AppUserMembershipPage,
} from '../ports/app-user-directory.js';

export const DEFAULT_APP_USERS_PAGE_SIZE = 50;
export const MAX_APP_USERS_PAGE_SIZE = 100;

/**
 * The CMS app users section: every active membership across all buildings (a person in
 * two units is two rows), by name, phone or contract.
 */
@Injectable()
export class ListAppUsersUseCase {
  constructor(private readonly directory: AppUserDirectory) {}

  async execute(
    filters: AppUserFilters = {},
    cursor?: string,
    limit?: number,
  ): Promise<AppUserMembershipPage> {
    // Nothing asked, nothing listed: a list of everyone everywhere is only noise.
    if (!filters.search && !filters.contractId) {
      return { items: [], nextCursor: null };
    }
    const decoded = cursor ? decodeAppUserCursor(cursor) : null;
    if (cursor && !decoded) throw new InvalidAppUserCursorError();
    return this.directory.search(filters, {
      cursor: decoded,
      limit: Math.min(
        limit ?? DEFAULT_APP_USERS_PAGE_SIZE,
        MAX_APP_USERS_PAGE_SIZE,
      ),
    });
  }
}
