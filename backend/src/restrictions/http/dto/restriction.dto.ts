import { ApiProperty } from '@nestjs/swagger';
import {
  RESTRICTION_SCOPES,
  type RestrictionScope,
} from '../../../access/domain/access-policy.js';
import type { AuditActorType } from '../../../shared/application/ports/audit-trail.js';
import type { RestrictionsAtLevel } from '../../application/use-cases/restriction.use-cases.js';
import { GATE_TYPES, type GateType } from '../../../gates/domain/gate.js';
import type { EffectiveAccess } from '../../domain/effective-access.js';
import { SERVICES, type Service } from '../../domain/restriction.js';

const ACTOR_TYPES = ['cms_user', 'member'];

export class GateRestrictionDto {
  id: string;

  gateId: string;

  /** @example "Main gate" */
  gateName: string;

  /** Who created it. Restrictions set from the CMS can't be lifted by members. */
  @ApiProperty({ enum: ACTOR_TYPES })
  createdByType: AuditActorType;

  createdById: string;

  createdAt: Date;
}

export class ServiceRestrictionDto {
  id: string;

  @ApiProperty({ enum: SERVICES, example: 'remote_open' })
  service: Service;

  @ApiProperty({ enum: ACTOR_TYPES })
  createdByType: AuditActorType;

  createdById: string;

  createdAt: Date;
}

/** Restrictions set at exactly this level (not the inherited ones). */
export class RestrictionsAtLevelDto {
  @ApiProperty({ type: [GateRestrictionDto] })
  gates: GateRestrictionDto[];

  @ApiProperty({ type: [ServiceRestrictionDto] })
  services: ServiceRestrictionDto[];

  static from(restrictions: RestrictionsAtLevel): RestrictionsAtLevelDto {
    return {
      gates: restrictions.gates.map((r) => ({
        id: r.id,
        gateId: r.gateId,
        gateName: r.gateName,
        createdByType: r.createdByType,
        createdById: r.createdById,
        createdAt: r.createdAt,
      })),
      services: restrictions.services.map((r) => ({
        id: r.id,
        service: r.service,
        createdByType: r.createdByType,
        createdById: r.createdById,
        createdAt: r.createdAt,
      })),
    };
  }
}

export class GateAccessDto {
  gateId: string;

  /** @example "Main gate" */
  name: string;

  /** Who it is for. */
  @ApiProperty({ enum: GATE_TYPES })
  type: GateType;

  allowed: boolean;

  /** Widest level that restricts it; null when allowed. */
  @ApiProperty({ enum: RESTRICTION_SCOPES, nullable: true, example: 'unit' })
  restrictedAt: RestrictionScope | null;
}

export class ServiceAccessDto {
  @ApiProperty({ enum: SERVICES })
  service: Service;

  allowed: boolean;

  @ApiProperty({ enum: RESTRICTION_SCOPES, nullable: true, example: null })
  restrictedAt: RestrictionScope | null;
}

/**
 * What the member can use after combining contract, unit and member restrictions.
 * Schedules and suspension are not included.
 */
export class EffectiveAccessDto {
  @ApiProperty({ type: [GateAccessDto] })
  gates: GateAccessDto[];

  @ApiProperty({ type: [ServiceAccessDto] })
  services: ServiceAccessDto[];

  static from(access: EffectiveAccess): EffectiveAccessDto {
    return { gates: access.gates, services: access.services };
  }
}
