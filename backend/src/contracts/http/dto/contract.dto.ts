import { PartialType } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { MAX_MEMBER_LIMIT, type Contract } from '../../domain/contract.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

export class CreateContractDto {
  /** @example "Torres del Parque" */
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  name: string;

  /** @example "Cra. 5 #26-40, Bogotá" */
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MaxLength(200)
  address?: string | null;

  /**
   * IANA time zone of the site; schedules are evaluated in it.
   * @example "America/Bogota"
   */
  @IsString()
  @MaxLength(64)
  timezone: string;

  /**
   * Maximum primary members per unit. Defaults to 2.
   * @example 2
   */
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(MAX_MEMBER_LIMIT)
  maxPrimaryPerUnit?: number;

  /**
   * Maximum secondary members per unit. Defaults to 2.
   * @example 2
   */
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(MAX_MEMBER_LIMIT)
  maxSecondaryPerUnit?: number;

  /**
   * Maximum employees per unit. Defaults to 2.
   * @example 2
   */
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(MAX_MEMBER_LIMIT)
  maxEmployeePerUnit?: number;
}

/**
 * Every field is optional. Lowering a limit never removes existing members; it only
 * blocks new ones while a unit is at or above it. Send `address: null` to clear it.
 */
export class UpdateContractDto extends PartialType(CreateContractDto) {}

export class ContractResponseDto {
  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  id: string;

  /** @example "Torres del Parque" */
  name: string;

  /** @example "Cra. 5 #26-40, Bogotá" */
  address: string | null;

  /** @example "America/Bogota" */
  timezone: string;

  /** @example 2 */
  maxPrimaryPerUnit: number;

  /** @example 2 */
  maxSecondaryPerUnit: number;

  /** @example 2 */
  maxEmployeePerUnit: number;

  createdAt: Date;

  updatedAt: Date;

  static from(contract: Contract): ContractResponseDto {
    return {
      id: contract.id,
      name: contract.name,
      address: contract.address,
      timezone: contract.timezone,
      maxPrimaryPerUnit: contract.maxPrimaryPerUnit,
      maxSecondaryPerUnit: contract.maxSecondaryPerUnit,
      maxEmployeePerUnit: contract.maxEmployeePerUnit,
      createdAt: contract.createdAt,
      updatedAt: contract.updatedAt,
    };
  }
}
