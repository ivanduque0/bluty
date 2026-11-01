import {
  BadRequestException,
  Body,
  Controller,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiHeader,
  ApiNotFoundResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { AppUserThrottlerGuard } from '../../app-auth/http/app-user-throttler.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import { OpenGateUseCase } from '../application/use-cases/open-gate.use-case.js';
import { OpenGateDto, OpenGateResponseDto } from './dto/open-gate.dto.js';
import { RemoteOpeningErrorFilter } from './remote-opening-error.filter.js';

/** A person taps a few times at most: more points to a script. */
const OPEN_RATE_LIMIT = { default: { limit: 10, ttl: 60_000 } };

// Own tag: the mobile client (mobile/swagger_parser.yaml) only generates the tags it lists,
// so it doesn't change until the app adds remote opening.
@ApiTags('App: remote opening')
@ApiBearerAuth(APP_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('app/gates')
@UseGuards(AppJwtGuard)
@UseFilters(RemoteOpeningErrorFilter)
export class AppGatesController {
  constructor(private readonly openGate: OpenGateUseCase) {}

  /**
   * Opens a gate over the internet, through its controller (ADR-0015). Waits for the
   * controller's reply, up to 15 s, and answers granted, denied or failed with a reason.
   * Every attempt is recorded in the access log by the backend: the app doesn't queue it.
   * Safe to retry with the same eventId: nothing is sent again; a retry while the first
   * request still waits gets the same reply, a later one the stored outcome.
   * Limited to 10 requests per minute per user.
   */
  @Post(':gateId/open')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AppUserThrottlerGuard)
  @Throttle(OPEN_RATE_LIMIT)
  @ApiHeader({
    name: 'X-Device-Identifier',
    required: true,
    description: 'Same value sent on login (ADR-0007).',
  })
  @ApiBadRequestResponse({
    description:
      'Invalid body or gate id, or missing X-Device-Identifier header',
  })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description:
      'MEMBERSHIP_NOT_FOUND (not one of the user’s) or GATE_NOT_FOUND (unknown, deleted or of another contract)',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description:
      'DEVICE_MISMATCH: log out and wipe local data. EVENT_ID_TAKEN: the eventId belongs to another event',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  async open(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Headers('x-device-identifier') deviceIdentifier: string | undefined,
    @Param('gateId', new ParseUUIDPipe()) gateId: string,
    @Body() body: OpenGateDto,
  ): Promise<OpenGateResponseDto> {
    if (!deviceIdentifier) {
      throw new BadRequestException('X-Device-Identifier header is required');
    }
    return OpenGateResponseDto.from(
      await this.openGate.execute(principal, deviceIdentifier, {
        ...body,
        gateId,
      }),
    );
  }
}
