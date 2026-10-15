import { Injectable } from '@nestjs/common';
import { ResolveActingPrimaryUseCase } from '../../../memberships/application/use-cases/resolve-acting-primary.use-case.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { InvalidCursorError } from '../../domain/access-event-errors.js';
import { decodeCursor } from '../../domain/event-cursor.js';
import {
  AccessEventRepository,
  type EventFilters,
  type EventPage,
  type PageRequest,
} from '../ports/access-event.repository.js';

export const DEFAULT_PAGE_SIZE = 50;
export const MAX_PAGE_SIZE = 100;

function pageRequest(cursor?: string, limit?: number): PageRequest {
  const decoded = cursor ? decodeCursor(cursor) : null;
  if (cursor && !decoded) throw new InvalidCursorError();
  return {
    cursor: decoded,
    limit: Math.min(limit ?? DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE),
  };
}

/** The access log of a building, newest first, for the CMS. */
@Injectable()
export class ListContractEventsUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly events: AccessEventRepository,
  ) {}

  async execute(
    contractId: string,
    filters: EventFilters,
    cursor?: string,
    limit?: number,
  ): Promise<EventPage> {
    const page = pageRequest(cursor, limit);
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.events.listForContract(contractId, filters, page);
  }
}

/**
 * The access log of one unit, newest first, for its primary members in the app: every
 * attempt of its members (theirs included). Anyone else gets NOT_PRIMARY_OF_UNIT, whether
 * or not the unit exists.
 */
@Injectable()
export class ListUnitEventsUseCase {
  constructor(
    private readonly actingPrimary: ResolveActingPrimaryUseCase,
    private readonly events: AccessEventRepository,
  ) {}

  async execute(
    userId: string,
    contractId: string,
    unitId: string,
    filters: Omit<EventFilters, 'unitId'>,
    cursor?: string,
    limit?: number,
  ): Promise<EventPage> {
    const page = pageRequest(cursor, limit);
    await this.actingPrimary.execute(userId, contractId, unitId);
    return this.events.listForContract(
      contractId,
      { ...filters, unitId },
      page,
    );
  }
}

/** The user's own access history in the app, newest first. */
@Injectable()
export class ListMyEventsUseCase {
  constructor(private readonly events: AccessEventRepository) {}

  async execute(
    userId: string,
    cursor?: string,
    limit?: number,
  ): Promise<EventPage> {
    return this.events.listForUser(userId, pageRequest(cursor, limit));
  }
}
