import { Transform } from 'class-transformer';
import { IsString, MaxLength, MinLength } from 'class-validator';
import type { Unit } from '../../domain/unit.js';

export class UnitInputDto {
  /**
   * Unique among the contract's active units.
   * @example "Apt 4B"
   */
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MinLength(1)
  @MaxLength(60)
  label: string;
}

export class UnitResponseDto {
  /** @example "9b2c4d6e-8f0a-4b1c-9d3e-5f7a9b1c3d5e" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "Apt 4B" */
  label: string;

  createdAt: Date;

  updatedAt: Date;

  static from(unit: Unit): UnitResponseDto {
    return {
      id: unit.id,
      contractId: unit.contractId,
      label: unit.label,
      createdAt: unit.createdAt,
      updatedAt: unit.updatedAt,
    };
  }
}
