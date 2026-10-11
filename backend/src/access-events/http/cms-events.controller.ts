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
  ApiNotFoundResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { CmsRolesGuard } from '../../cms-auth/http/cms-roles.guard.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import { ListContractEventsUseCase } from '../application/use-cases/list-events.use-cases.js';
import { AccessEventsErrorFilter } from './access-events-error.filter.js';
import {
  ContractEventsQueryDto,
  EventPageDto,
} from './dto/access-event.dto.js';

@ApiTags('Access events')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('cms/contracts/:contractId/events')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(AccessEventsErrorFilter)
export class CmsEventsController {
  constructor(private readonly listEvents: ListContractEventsUseCase) {}

  /** The building's access log, newest first, with optional filters. */
  @Get()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid filters, or INVALID_CURSOR',
  })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CONTRACT_NOT_FOUND',
  })
  async list(
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Query() { cursor, limit, ...filters }: ContractEventsQueryDto,
  ): Promise<EventPageDto> {
    return EventPageDto.from(
      await this.listEvents.execute(contractId, filters, cursor, limit),
    );
  }
}
