import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Post,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import {
  DomainErrorResponseDto,
  ValidationErrorResponseDto,
} from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import type { AppPrincipal } from '../application/ports/app-access-token-issuer.js';
import { AppLoginUseCase } from '../application/use-cases/app-login.use-case.js';
import { AppLogoutUseCase } from '../application/use-cases/app-logout.use-case.js';
import { GetAppProfileUseCase } from '../application/use-cases/get-app-profile.use-case.js';
import { RefreshAppSessionUseCase } from '../application/use-cases/refresh-app-session.use-case.js';
import { AppAuthErrorFilter } from './app-auth-error.filter.js';
import { AppJwtGuard } from './app-jwt.guard.js';
import { CurrentAppPrincipal } from './current-app-principal.decorator.js';
import {
  AppLoginDto,
  AppLogoutDto,
  AppRefreshDto,
  AppSessionTokensDto,
} from './dto/app-auth.dto.js';
import { AppProfileDto } from './dto/app-profile.dto.js';

/**
 * Limits per client IP. Looser than the CMS's: many phones share an IP behind mobile
 * carriers' NAT, and the login has no password to brute-force.
 */
const LOGIN_RATE_LIMIT = { default: { limit: 10, ttl: 60_000 } };
const REFRESH_RATE_LIMIT = { default: { limit: 30, ttl: 60_000 } };

@ApiTags('App auth')
@Controller('app')
@UseFilters(AppAuthErrorFilter)
export class AppAuthController {
  constructor(
    private readonly loginUseCase: AppLoginUseCase,
    private readonly refreshSession: RefreshAppSessionUseCase,
    private readonly logoutUseCase: AppLogoutUseCase,
    private readonly getProfile: GetAppProfileUseCase,
  ) {}

  /**
   * Log in with a phone number from this device (ADR-0007). The first login binds the
   * device; later logins only work from it until a CMS user releases it.
   */
  @Post('auth/login')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(LOGIN_RATE_LIMIT)
  @ApiBadRequestResponse({
    type: ValidationErrorResponseDto,
    description: 'Invalid body, or INVALID_PHONE',
  })
  @ApiUnauthorizedResponse({
    type: DomainErrorResponseDto,
    description: 'NOT_REGISTERED: the number has no access to any building',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'DEVICE_MISMATCH: the number is bound to another phone',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  login(@Body() body: AppLoginDto): Promise<AppSessionTokensDto> {
    return this.loginUseCase.execute({
      ...body,
      deviceName: body.deviceName ?? null,
    });
  }

  /**
   * Exchange a refresh token for a new session, extending it. The token is rotated:
   * reusing an old one ends every session of the device. A different device identifier
   * means the app must log out and wipe its data.
   */
  @Post('auth/refresh')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(REFRESH_RATE_LIMIT)
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  @ApiUnauthorizedResponse({
    type: DomainErrorResponseDto,
    description: 'INVALID_REFRESH_TOKEN or NOT_REGISTERED',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'DEVICE_MISMATCH',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  refresh(@Body() body: AppRefreshDto): Promise<AppSessionTokensDto> {
    return this.refreshSession.execute(
      body.refreshToken,
      body.deviceIdentifier,
    );
  }

  /**
   * Revoke a refresh token. Always succeeds. The device stays bound to the account.
   */
  @Post('auth/logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  logout(@Body() body: AppLogoutDto): Promise<void> {
    return this.logoutUseCase.execute(body.refreshToken);
  }

  /** The logged-in user, this device and their memberships (suspended ones included). */
  @Get('me')
  @UseGuards(AppJwtGuard)
  @ApiBearerAuth(APP_BEARER_AUTH)
  @ApiUnauthorizedResponse({
    description: 'Missing or invalid access token, or the device was released',
  })
  async me(
    @CurrentAppPrincipal() principal: AppPrincipal,
  ): Promise<AppProfileDto> {
    return AppProfileDto.from(await this.getProfile.execute(principal));
  }
}
