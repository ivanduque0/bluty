import {
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Query,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiForbiddenResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import { ListUnitEventsUseCase } from '../application/use-cases/list-events.use-cases.js';
import { AccessEventsErrorFilter } from './access-events-error.filter.js';
import { EventPageDto, UnitEventsQueryDto } from './dto/access-event.dto.js';

@ApiTags('App: access events')
@ApiBearerAuth(APP_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('app/contracts/:contractId/units/:unitId/events')
@UseGuards(AppJwtGuard)
@UseFilters(AccessEventsErrorFilter)
export class AppUnitEventsController {
  constructor(private readonly listUnitEvents: ListUnitEventsUseCase) {}

  /**
   * The unit's access log, newest first, for its primary members: every attempt of its
   * members, with the same filters as the CMS log.
   */
  @Get()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid filters, or INVALID_CURSOR',
  })
  @ApiForbiddenResponse({
    type: DomainErrorResponseDto,
    description:
      'NOT_PRIMARY_OF_UNIT: not an active primary member of this unit',
  })
  async list(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Query() { cursor, limit, ...filters }: UnitEventsQueryDto,
  ): Promise<EventPageDto> {
    return EventPageDto.from(
      await this.listUnitEvents.execute(
        principal.userId,
        contractId,
        unitId,
        filters,
        cursor,
        limit,
      ),
    );
  }
}
