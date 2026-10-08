import type { Prisma, PrismaClient } from '../../generated/prisma/client.js';

/** Prisma client or an interactive transaction client: adapters work with either. */
export type PrismaExecutor = PrismaClient | Prisma.TransactionClient;
