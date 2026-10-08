import {
  AuditTrail,
  type AuditEntry,
} from '../application/ports/audit-trail.js';
import type { PrismaExecutor } from './prisma-executor.js';

export class PrismaAuditTrail extends AuditTrail {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async record(entry: AuditEntry): Promise<void> {
    await this.db.auditLog.create({ data: entry });
  }
}
