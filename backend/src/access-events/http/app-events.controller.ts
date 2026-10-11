import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Post,
  Query,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiHeader,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import { ListMyEventsUseCase } from '../application/use-cases/list-events.use-cases.js';
import { ReportAppEventsUseCase } from '../application/use-cases/report-app-events.use-case.js';
import { AccessEventsErrorFilter } from './access-events-error.filter.js';
import {
  EventPageDto,
  PageQueryDto,
  ReportEventsDto,
  ReportEventsResponseDto,
} from './dto/access-event.dto.js';

@ApiTags('App: access events')
@ApiBearerAuth(APP_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('app/events')
@UseGuards(AppJwtGuard)
@UseFilters(AccessEventsErrorFilter)
export class AppEventsController {
  constructor(
    private readonly reportEvents: ReportAppEventsUseCase,
    private readonly listMyEvents: ListMyEventsUseCase,
  ) {}

  /**
   * Upload BLE attempts queued while offline, up to 100 at a time. Safe to retry: each
   * event is stored once (ADR-0003). Each gets its own result; remove every event from the
   * queue whatever its status.
   */
  @Post('batch')
  @HttpCode(HttpStatus.OK)
  @ApiHeader({
    name: 'X-Device-Identifier',
    required: true,
    description: 'Same value sent on login (ADR-0007).',
  })
  @ApiBadRequestResponse({
    description: 'Invalid body or missing X-Device-Identifier header',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'DEVICE_MISMATCH: log out and wipe local data',
  })
  async batch(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Headers('x-device-identifier') deviceIdentifier: string | undefined,
    @Body() body: ReportEventsDto,
  ): Promise<ReportEventsResponseDto> {
    if (!deviceIdentifier) {
      throw new BadRequestException('X-Device-Identifier header is required');
    }
    return ReportEventsResponseDto.from(
      await this.reportEvents.execute(
        principal,
        deviceIdentifier,
        body.events.map(({ eventId, reason, ...event }) => ({
          ...event,
          id: eventId,
          reason: reason ?? null,
        })),
      ),
    );
  }

  /** The user's own access history, newest first. */
  @Get()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'INVALID_CURSOR',
  })
  async history(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Query() query: PageQueryDto,
  ): Promise<EventPageDto> {
    return EventPageDto.from(
      await this.listMyEvents.execute(
        principal.userId,
        query.cursor,
        query.limit,
      ),
    );
  }
}
