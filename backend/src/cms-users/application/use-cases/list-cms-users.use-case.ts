import { Injectable } from '@nestjs/common';
import type { CmsUser } from '../../domain/cms-user.js';
import { CmsUserRepository } from '../ports/cms-user.repository.js';

@Injectable()
export class ListCmsUsersUseCase {
  constructor(private readonly users: CmsUserRepository) {}

  execute(): Promise<CmsUser[]> {
    return this.users.listActive();
  }
}
