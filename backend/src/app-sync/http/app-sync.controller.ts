import {
  BadRequestException,
  Controller,
  Get,
  Header,
  Headers,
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
import { AppAuthErrorFilter } from '../../app-auth/http/app-auth-error.filter.js';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import { GetSyncDataUseCase } from '../application/use-cases/get-sync-data.use-case.js';
import { SyncResponseDto } from './dto/sync.dto.js';

@ApiTags('App: sync')
@ApiBearerAuth(APP_BEARER_AUTH)
@Controller('app/sync')
@UseGuards(AppJwtGuard)
@UseFilters(AppAuthErrorFilter)
export class AppSyncController {
  constructor(private readonly getSyncData: GetSyncDataUseCase) {}

  /**
   * Permissions, schedules and controller secrets for offline (BLE) opening. Call it on
   * login and in the background; without a sync for `validityDays`, the app must refuse
   * BLE opens. Records the sync time on the device. Not cacheable: it carries secrets.
   *
   * The device identifier is compared on the server and never returned. On
   * DEVICE_MISMATCH (or 401) the app must log out and wipe local data, secrets included.
   */
  @Get()
  @Header('Cache-Control', 'no-store')
  @ApiHeader({
    name: 'X-Device-Identifier',
    required: true,
    description:
      'Same value sent on login (ANDROID_ID / Keychain UUID, ADR-0007).',
  })
  @ApiBadRequestResponse({ description: 'Missing X-Device-Identifier header' })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'DEVICE_MISMATCH: log out and wipe local data',
  })
  @ApiUnauthorizedResponse({
    description:
      'Missing or invalid access token, or the device was released: log out and wipe local data',
  })
  async sync(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Headers('x-device-identifier') deviceIdentifier: string | undefined,
  ): Promise<SyncResponseDto> {
    if (!deviceIdentifier) {
      throw new BadRequestException('X-Device-Identifier header is required');
    }
    return SyncResponseDto.from(
      await this.getSyncData.execute(principal, deviceIdentifier),
    );
  }
}
