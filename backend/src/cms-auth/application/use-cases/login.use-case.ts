import { Injectable } from '@nestjs/common';
import { normalizeEmail } from '../../../shared/domain/email.js';
import { InvalidCredentialsError } from '../../domain/cms-auth-errors.js';
import { CmsAccountRepository } from '../ports/cms-account.repository.js';
import { PasswordHasher } from '../ports/password-hasher.js';
import { RefreshTokenRepository } from '../ports/refresh-token.repository.js';
import { SessionIssuer, type CmsSessionTokens } from '../session-issuer.js';

export interface LoginCommand {
  email: string;
  password: string;
}

@Injectable()
export class LoginUseCase {
  constructor(
    private readonly accounts: CmsAccountRepository,
    private readonly refreshTokens: RefreshTokenRepository,
    private readonly passwords: PasswordHasher,
    private readonly sessions: SessionIssuer,
  ) {}

  async execute({ email, password }: LoginCommand): Promise<CmsSessionTokens> {
    const account = await this.accounts.findActiveByEmail(
      normalizeEmail(email),
    );
    // Verify even when the account doesn't exist, so timing doesn't reveal valid emails.
    const valid = await this.passwords.verify(account?.passwordHash, password);
    if (!account || !valid) throw new InvalidCredentialsError();

    return this.sessions.start(account, this.refreshTokens);
  }
}
