import { Controller, Get, Query, UseFilters, UseGuards } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { CmsRolesGuard } from '../../cms-auth/http/cms-roles.guard.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import { ListAppUsersUseCase } from '../application/use-cases/list-app-users.use-case.js';
import {
  AppUsersQueryDto,
  AppUserMembershipPageDto,
} from './dto/app-user-summary.dto.js';
import { MembershipsErrorFilter } from './memberships-error.filter.js';

/** App users and their units across all buildings, for the CMS. Super admins and staff. */
@ApiTags('App users')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('cms/app-users')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(MembershipsErrorFilter)
export class AppUsersController {
  constructor(private readonly listAppUsers: ListAppUsersUseCase) {}

  /**
   * Active memberships matching a name or phone and/or a contract, alphabetically by
   * person (someone in two units is two rows). Without either filter the list is empty.
   */
  @Get()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid query, or INVALID_CURSOR',
  })
  async list(
    @Query() { search, contractId, cursor, limit }: AppUsersQueryDto,
  ): Promise<AppUserMembershipPageDto> {
    return AppUserMembershipPageDto.from(
      await this.listAppUsers.execute({ search, contractId }, cursor, limit),
    );
  }
}
