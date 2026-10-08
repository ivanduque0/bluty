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
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import type { CmsPrincipal } from '../application/ports/access-token-issuer.js';
import type { CmsRole } from '../domain/cms-role.js';
import type { CmsSessionTokens } from '../application/session-issuer.js';
import { GetCurrentAccountUseCase } from '../application/use-cases/get-current-account.use-case.js';
import { LoginUseCase } from '../application/use-cases/login.use-case.js';
import { LogoutUseCase } from '../application/use-cases/logout.use-case.js';
import { RefreshSessionUseCase } from '../application/use-cases/refresh-session.use-case.js';
import { CmsAuthErrorFilter } from './cms-auth-error.filter.js';
import { CmsJwtGuard } from './cms-jwt.guard.js';
import { CurrentCmsPrincipal } from './current-cms-principal.decorator.js';
import { LoginDto } from './dto/login.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';

/** Brute-force protection: limits per client IP on the unauthenticated endpoints. */
const AUTH_RATE_LIMIT = { default: { limit: 5, ttl: 60_000 } };

export interface CurrentAccountResponse {
  id: string;
  email: string;
  fullName: string;
  role: CmsRole;
  createdAt: Date;
}

@Controller('cms/auth')
@UseFilters(CmsAuthErrorFilter)
export class CmsAuthController {
  constructor(
    private readonly loginUseCase: LoginUseCase,
    private readonly refreshSession: RefreshSessionUseCase,
    private readonly logoutUseCase: LogoutUseCase,
    private readonly getCurrentAccount: GetCurrentAccountUseCase,
  ) {}

  @Post('login')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(AUTH_RATE_LIMIT)
  login(@Body() body: LoginDto): Promise<CmsSessionTokens> {
    return this.loginUseCase.execute(body);
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @UseGuards(ThrottlerGuard)
  @Throttle(AUTH_RATE_LIMIT)
  refresh(@Body() body: RefreshTokenDto): Promise<CmsSessionTokens> {
    return this.refreshSession.execute(body.refreshToken);
  }

  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  logout(@Body() body: RefreshTokenDto): Promise<void> {
    return this.logoutUseCase.execute(body.refreshToken);
  }

  /** The current account, never including the password hash. */
  @Get('me')
  @UseGuards(CmsJwtGuard)
  async me(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
  ): Promise<CurrentAccountResponse> {
    const { id, email, fullName, role, createdAt } =
      await this.getCurrentAccount.execute(principal.id);
    return { id, email, fullName, role, createdAt };
  }
}
