import { Transform } from 'class-transformer';
import { IsString, MaxLength, MinLength } from 'class-validator';
import type { Gate } from '../../domain/gate.js';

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
}

export class GateResponseDto {
  /** @example "4e6f8a0b-2c4d-4e6f-8a0b-2c4d6e8f0a1b" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "Main gate" */
  name: string;

  createdAt: Date;

  updatedAt: Date;

  static from(gate: Gate): GateResponseDto {
    return {
      id: gate.id,
      contractId: gate.contractId,
      name: gate.name,
      createdAt: gate.createdAt,
      updatedAt: gate.updatedAt,
    };
  }
}
