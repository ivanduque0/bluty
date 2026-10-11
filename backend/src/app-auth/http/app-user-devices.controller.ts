import {
  Controller,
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
  ApiBearerAuth,
  ApiNotFoundResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { CmsRolesGuard } from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  ListUserDevicesUseCase,
  ReleaseUserDeviceUseCase,
} from '../application/use-cases/user-device.use-cases.js';
import { AppAuthErrorFilter } from './app-auth-error.filter.js';
import { UserDeviceDto } from './dto/app-profile.dto.js';

/** The phones app users are bound to. The user id comes with each member in the CMS. */
@ApiTags('App user devices')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('cms/app-users/:userId/devices')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(AppAuthErrorFilter)
export class AppUserDevicesController {
  constructor(
    private readonly listDevices: ListUserDevicesUseCase,
    private readonly releaseDevice: ReleaseUserDeviceUseCase,
  ) {}

  /** Current and previous devices of an app user, newest first. */
  @Get()
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'APP_USER_NOT_FOUND',
  })
  async list(
    @Param('userId', new ParseUUIDPipe()) userId: string,
  ): Promise<UserDeviceDto[]> {
    return (await this.listDevices.execute(userId)).map(UserDeviceDto.from);
  }

  /**
   * Release the user's current device, e.g. when they change phones. Its sessions end
   * immediately and the next login binds the new phone. Audited.
   */
  @Post('release')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'APP_USER_NOT_FOUND or NO_ACTIVE_DEVICE',
  })
  release(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('userId', new ParseUUIDPipe()) userId: string,
  ): Promise<void> {
    return this.releaseDevice.execute(actor, userId);
  }
}
