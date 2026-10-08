import {
  Body,
  Controller,
  Delete,
  Get,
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
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import {
  CmsRoles,
  CmsRolesGuard,
} from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import {
  DomainErrorResponseDto,
  ValidationErrorResponseDto,
} from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import { CreateCmsUserUseCase } from '../application/use-cases/create-cms-user.use-case.js';
import { DeleteCmsUserUseCase } from '../application/use-cases/delete-cms-user.use-case.js';
import { ListCmsUsersUseCase } from '../application/use-cases/list-cms-users.use-case.js';
import { CmsUsersErrorFilter } from './cms-users-error.filter.js';
import { CmsUserResponseDto } from './dto/cms-user-response.dto.js';
import { CreateCmsUserDto } from './dto/create-cms-user.dto.js';

@ApiTags('CMS users')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('cms/users')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(CmsUsersErrorFilter)
export class CmsUsersController {
  constructor(
    private readonly listCmsUsers: ListCmsUsersUseCase,
    private readonly createCmsUser: CreateCmsUserUseCase,
    private readonly deleteCmsUser: DeleteCmsUserUseCase,
  ) {}

  /** List active CMS users. Any CMS role. */
  @Get()
  async list(): Promise<CmsUserResponseDto[]> {
    return (await this.listCmsUsers.execute()).map(CmsUserResponseDto.from);
  }

  /** Create a CMS user. Super admins only; recorded in the audit log. */
  @Post()
  @CmsRoles('super_admin')
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  @ApiForbiddenResponse({ description: 'Requires super_admin' })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'EMAIL_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Body() body: CreateCmsUserDto,
  ): Promise<CmsUserResponseDto> {
    return CmsUserResponseDto.from(
      await this.createCmsUser.execute(actor, body),
    );
  }

  /**
   * Soft-delete a CMS user and revoke all their sessions. Super admins only;
   * recorded in the audit log. Users cannot delete themselves.
   */
  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @CmsRoles('super_admin')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'CANNOT_DELETE_SELF, or invalid id',
  })
  @ApiForbiddenResponse({ description: 'Requires super_admin' })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CMS_USER_NOT_FOUND',
  })
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('id', new ParseUUIDPipe()) id: string,
  ): Promise<void> {
    return this.deleteCmsUser.execute(actor, id);
  }
}
