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
  ApiNotFoundResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import {
  DomainErrorResponseDto,
  ValidationErrorResponseDto,
} from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import type { CmsPrincipal } from '../application/ports/access-token-issuer.js';
import { GetCurrentAccountUseCase } from '../application/use-cases/get-current-account.use-case.js';
import { LoginUseCase } from '../application/use-cases/login.use-case.js';
import { LogoutUseCase } from '../application/use-cases/logout.use-case.js';
import { RefreshSessionUseCase } from '../application/use-cases/refresh-session.use-case.js';
import { CmsAuthErrorFilter } from './cms-auth-error.filter.js';
import { CmsJwtGuard } from './cms-jwt.guard.js';
import { CurrentCmsPrincipal } from './current-cms-principal.decorator.js';
import { CurrentAccountDto } from './dto/current-account.dto.js';
import { LoginDto } from './dto/login.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { SessionTokensDto } from './dto/session-tokens.dto.js';
import {
  byLoginEmail,
  byRefreshSession,
  perMinute,
} from './cms-rate-limits.js';

/** Brute-force protection: limits per client IP on the unauthenticated endpoints. */

@ApiTags('CMS auth')
@Controller('cms/auth')
@UseFilters(CmsAuthErrorFilter)
export class CmsAuthController {
  constructor(
    private readonly loginUseCase: LoginUseCase,
    private readonly refreshSession: RefreshSessionUseCase,
    private readonly logoutUseCase: LogoutUseCase,
    private readonly getCurrentAccount: GetCurrentAccountUseCase,
  ) {}

  /**
   * Log in with email and password. Rate-limited to 5 requests per minute per IP.
   * The same error is returned for an unknown email and a wrong password.
   */
  @Post('login')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(perMinute(byLoginEmail))
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  @ApiUnauthorizedResponse({
    type: DomainErrorResponseDto,
    description: 'INVALID_CREDENTIALS',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  login(@Body() body: LoginDto): Promise<SessionTokensDto> {
    return this.loginUseCase.execute(body);
  }

  /**
   * Exchange a refresh token for a new session. The token is rotated: reusing an
   * already used token is treated as theft and revokes every session of the user.
   */
  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(perMinute(byRefreshSession))
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  @ApiUnauthorizedResponse({
    type: DomainErrorResponseDto,
    description: 'INVALID_REFRESH_TOKEN',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  refresh(@Body() body: RefreshTokenDto): Promise<SessionTokensDto> {
    return this.refreshSession.execute(body.refreshToken);
  }

  /** Revoke a refresh token. Always succeeds, so it doesn't reveal whether a token exists. */
  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiBadRequestResponse({ type: ValidationErrorResponseDto })
  logout(@Body() body: RefreshTokenDto): Promise<void> {
    return this.logoutUseCase.execute(body.refreshToken);
  }

  /** The account of the authenticated CMS user. */
  @Get('me')
  @UseGuards(CmsJwtGuard)
  @ApiBearerAuth(CMS_BEARER_AUTH)
  @ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CMS_ACCOUNT_NOT_FOUND (deleted after the token was issued)',
  })
  async me(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
  ): Promise<CurrentAccountDto> {
    const { id, email, fullName, role, createdAt } =
      await this.getCurrentAccount.execute(principal.id);
    return { id, email, fullName, role, createdAt };
  }
}
