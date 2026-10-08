import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import { RefreshTokenUnitOfWork } from '../application/ports/refresh-token-unit-of-work.js';
import type { RefreshTokenRepository } from '../application/ports/refresh-token.repository.js';
import { PrismaRefreshTokenRepository } from './prisma-refresh-token.repository.js';

@Injectable()
export class PrismaRefreshTokenUnitOfWork extends RefreshTokenUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(
    work: (refreshTokens: RefreshTokenRepository) => Promise<T>,
  ): Promise<T> {
    return this.prisma.$transaction((db) =>
      work(new PrismaRefreshTokenRepository(db)),
    );
  }
}
