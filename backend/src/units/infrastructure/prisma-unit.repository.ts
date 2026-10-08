import type { Unit as UnitRow } from '../../generated/prisma/client.js';
import { isUniqueViolation } from '../../shared/infrastructure/prisma-errors.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { UnitRepository } from '../application/ports/unit.repository.js';
import { UnitLabelTakenError } from '../domain/unit-errors.js';
import type { Unit } from '../domain/unit.js';

export class PrismaUnitRepository extends UnitRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveById(
    contractId: string,
    unitId: string,
  ): Promise<Unit | null> {
    const row = await this.db.unit.findFirst({
      where: { id: unitId, contractId, deletedAt: null },
    });
    return row ? toDomain(row) : null;
  }

  async listActiveByContract(contractId: string): Promise<Unit[]> {
    const rows = await this.db.unit.findMany({
      where: { contractId, deletedAt: null },
      orderBy: { label: 'asc' },
    });
    return rows.map(toDomain);
  }

  async existsActiveLabel(
    contractId: string,
    label: string,
    exceptUnitId?: string,
  ): Promise<boolean> {
    const count = await this.db.unit.count({
      where: {
        contractId,
        label,
        deletedAt: null,
        ...(exceptUnitId && { id: { not: exceptUnitId } }),
      },
    });
    return count > 0;
  }

  async create(unit: { contractId: string; label: string }): Promise<Unit> {
    // The partial unique index (contract_id, label) WHERE deleted_at IS NULL covers the
    // race between existsActiveLabel and this insert.
    try {
      return toDomain(await this.db.unit.create({ data: unit }));
    } catch (error) {
      if (isUniqueViolation(error)) throw new UnitLabelTakenError();
      throw error;
    }
  }

  async rename(id: string, label: string): Promise<Unit> {
    try {
      return toDomain(
        await this.db.unit.update({ where: { id }, data: { label } }),
      );
    } catch (error) {
      if (isUniqueViolation(error)) throw new UnitLabelTakenError();
      throw error;
    }
  }

  async softDelete(id: string, at: Date): Promise<void> {
    await this.db.unit.update({ where: { id }, data: { deletedAt: at } });
  }
}

function toDomain(row: UnitRow): Unit {
  return {
    id: row.id,
    contractId: row.contractId,
    label: row.label,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
  };
}
