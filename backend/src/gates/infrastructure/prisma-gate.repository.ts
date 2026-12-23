import type { Gate as GateRow } from '../../generated/prisma/client.js';
import { isUniqueViolation } from '../../shared/infrastructure/prisma-errors.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { GateRepository } from '../application/ports/gate.repository.js';
import { GateNameTakenError } from '../domain/gate-errors.js';
import type { Gate, GateType } from '../domain/gate.js';

export class PrismaGateRepository extends GateRepository {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async findActiveById(
    contractId: string,
    gateId: string,
  ): Promise<Gate | null> {
    const row = await this.db.gate.findFirst({
      where: { id: gateId, contractId, deletedAt: null },
    });
    return row ? toDomain(row) : null;
  }

  async lockActiveById(
    contractId: string,
    gateId: string,
  ): Promise<Gate | null> {
    await this.db
      .$queryRaw`SELECT id FROM "gate" WHERE id = ${gateId}::uuid FOR UPDATE`;
    return this.findActiveById(contractId, gateId);
  }

  async hasActuator(gateId: string): Promise<boolean> {
    return (await this.db.actuator.count({ where: { gateId } })) > 0;
  }

  async listActiveByContract(contractId: string): Promise<Gate[]> {
    const rows = await this.db.gate.findMany({
      where: { contractId, deletedAt: null },
      orderBy: { name: 'asc' },
    });
    return rows.map(toDomain);
  }

  async existsActiveName(
    contractId: string,
    name: string,
    exceptGateId?: string,
  ): Promise<boolean> {
    const count = await this.db.gate.count({
      where: {
        contractId,
        name,
        deletedAt: null,
        ...(exceptGateId && { id: { not: exceptGateId } }),
      },
    });
    return count > 0;
  }

  async create(gate: {
    contractId: string;
    name: string;
    type: GateType;
  }): Promise<Gate> {
    // The partial unique index (contract_id, name) WHERE deleted_at IS NULL covers the
    // race between existsActiveName and this insert.
    try {
      return toDomain(await this.db.gate.create({ data: gate }));
    } catch (error) {
      if (isUniqueViolation(error)) throw new GateNameTakenError();
      throw error;
    }
  }

  async update(
    id: string,
    changes: { name: string; type: GateType },
  ): Promise<Gate> {
    try {
      return toDomain(
        await this.db.gate.update({ where: { id }, data: changes }),
      );
    } catch (error) {
      if (isUniqueViolation(error)) throw new GateNameTakenError();
      throw error;
    }
  }

  async softDelete(id: string, at: Date): Promise<void> {
    await this.db.gate.update({ where: { id }, data: { deletedAt: at } });
  }
}

function toDomain(row: GateRow): Gate {
  return {
    id: row.id,
    contractId: row.contractId,
    name: row.name,
    type: row.type,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
  };
}
