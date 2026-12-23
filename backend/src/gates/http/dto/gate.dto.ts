import { Transform } from 'class-transformer';
import {
  IsIn,
  IsString,
  MaxLength,
  MinLength,
  ValidateIf,
} from 'class-validator';
import { GATE_TYPES, type Gate, type GateType } from '../../domain/gate.js';

export class GateInputDto {
  /**
   * Unique among the contract's active gates.
   * @example "Main gate"
   */
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  name: string;

  /** Who it is for. When omitted, a new gate is a vehicle one and an existing one keeps its type. */
  @ValidateIf((dto: GateInputDto) => dto.type !== undefined)
  @IsIn(GATE_TYPES)
  type?: GateType;
}

export class GateResponseDto {
  /** @example "4e6f8a0b-2c4d-4e6f-8a0b-2c4d6e8f0a1b" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "Main gate" */
  name: string;

  /** Who it is for. */
  type: GateType;

  createdAt: Date;

  updatedAt: Date;

  static from(gate: Gate): GateResponseDto {
    return {
      id: gate.id,
      contractId: gate.contractId,
      name: gate.name,
      type: gate.type,
      createdAt: gate.createdAt,
      updatedAt: gate.updatedAt,
    };
  }
}
