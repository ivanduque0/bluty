import { Injectable } from '@nestjs/common';
import { CmsAccountNotFoundError } from '../../domain/cms-auth-errors.js';
import {
  CmsAccountRepository,
  type CmsAccount,
} from '../ports/cms-account.repository.js';

@Injectable()
export class GetCurrentAccountUseCase {
  constructor(private readonly accounts: CmsAccountRepository) {}

  async execute(id: string): Promise<CmsAccount> {
    const account = await this.accounts.findActiveById(id);
    if (!account) throw new CmsAccountNotFoundError();
    return account;
  }
}
