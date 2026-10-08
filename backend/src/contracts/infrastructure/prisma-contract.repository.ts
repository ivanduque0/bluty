import type { Contract as ContractRow } from '../../generated/prisma/client.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import {
  ContractRepository,
  type ContractChanges,
  type NewContract,
} from '../application/ports/contract.repository.js';
import type { Contract } from '../domain/contract.js';

export class PrismaContractRepository extends ContractRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveById(id: string): Promise<Contract | null> {
    const row = await this.db.contract.findFirst({
      where: { id, deletedAt: null },
    });
    return row ? toDomain(row) : null;
  }

  async listActive(): Promise<Contract[]> {
    const rows = await this.db.contract.findMany({
      where: { deletedAt: null },
      orderBy: { name: 'asc' },
    });
    return rows.map(toDomain);
  }

  async create(contract: NewContract): Promise<Contract> {
    return toDomain(await this.db.contract.create({ data: contract }));
  }

  async update(id: string, changes: ContractChanges): Promise<Contract> {
    return toDomain(
      await this.db.contract.update({ where: { id }, data: changes }),
    );
  }

  async softDelete(id: string, at: Date): Promise<void> {
    await this.db.contract.update({ where: { id }, data: { deletedAt: at } });
  }
}

function toDomain(row: ContractRow): Contract {
  return {
    id: row.id,
    name: row.name,
    address: row.address,
    timezone: row.timezone,
    maxPrimaryPerUnit: row.maxPrimaryPerUnit,
    maxSecondaryPerUnit: row.maxSecondaryPerUnit,
    maxEmployeePerUnit: row.maxEmployeePerUnit,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
  };
}
