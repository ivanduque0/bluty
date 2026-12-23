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
  Put,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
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
import { byCmsUser, perMinute } from '../../cms-auth/http/cms-rate-limits.js';
import { SessionTokensDto } from '../../cms-auth/http/dto/session-tokens.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  ChangeOwnPasswordUseCase,
  ResetCmsUserPasswordUseCase,
} from '../application/use-cases/cms-user-password.use-cases.js';
import { CreateCmsUserUseCase } from '../application/use-cases/create-cms-user.use-case.js';
import { DeleteCmsUserUseCase } from '../application/use-cases/delete-cms-user.use-case.js';
import { ListCmsUsersUseCase } from '../application/use-cases/list-cms-users.use-case.js';
import { CmsUsersErrorFilter } from './cms-users-error.filter.js';
import { CmsUserResponseDto } from './dto/cms-user-response.dto.js';
import { CreateCmsUserDto } from './dto/create-cms-user.dto.js';
import {
  ChangeOwnPasswordDto,
  ResetCmsUserPasswordDto,
} from './dto/password.dto.js';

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
    private readonly changeOwnPassword: ChangeOwnPasswordUseCase,
    private readonly resetPassword: ResetCmsUserPasswordUseCase,
  ) {}

  /**
   * Change your own password, confirming the current one. Ends every session, including
   * this one, and returns a fresh session to keep working. Super admins and staff. Audited.
   */
  // Declared before the ":id" routes, so "me" isn't read as an id.
  @Post('me/password')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  // Guessing the current password is limited like logging in, per user.
  @Throttle(perMinute(byCmsUser))
  @ApiOkResponse({ type: SessionTokensDto })
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body, WRONG_CURRENT_PASSWORD or PASSWORD_UNCHANGED',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  changePassword(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Body() body: ChangeOwnPasswordDto,
  ): Promise<SessionTokensDto> {
    return this.changeOwnPassword.execute(actor, body);
  }

  /** List active CMS users. Super admins and staff. */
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

  /**
   * Set another CMS user's password, e.g. when they forgot it. Ends all their sessions.
   * Super admins only; not for your own account (use POST me/password). Audited.
   */
  @Put(':id/password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @CmsRoles('super_admin')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or id, or CANNOT_RESET_OWN_PASSWORD',
  })
  @ApiForbiddenResponse({ description: 'Requires super_admin' })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CMS_USER_NOT_FOUND',
  })
  setPassword(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() body: ResetCmsUserPasswordDto,
  ): Promise<void> {
    return this.resetPassword.execute(actor, id, body.newPassword);
  }
}
