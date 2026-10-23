import { IsIP, IsOptional, IsUUID, ValidateIf } from 'class-validator';
import type { Actuator } from '../../domain/actuator.js';
import { NetworkSettingsDto } from './device-network.dto.js';

export class CreateActuatorDto {
  /**
   * Gate the actuator opens. A gate can have only one.
   * @example "5e7a9c1d-3f2b-4a6c-8d0e-2f4a6c8e0b1d"
   */
  @IsUUID()
  gateId: string;

  /**
   * Static IPv4 address on the site's network, set in the firmware. Unique among the
   * contract's controllers and actuators.
   * @example "192.168.1.20"
   */
  @IsIP('4')
  ipAddress: string;

  /**
   * Device network it joins (ADR-0014): its IP must be a host of it, other than the
   * gateway. Optional for now; without one it can't be linked or provisioned.
   * @example "9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f"
   */
  @IsOptional()
  @IsUUID()
  networkId?: string | null;
}

/** Every field is optional. */
export class UpdateActuatorDto {
  /** @example "192.168.1.21" */
  @ValidateIf((dto: UpdateActuatorDto) => dto.ipAddress !== undefined)
  @IsIP('4')
  ipAddress?: string;

  /**
   * Move it to another network, or to none with `null`. Refused while it's linked to
   * other devices: unlink it first.
   * @example "9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f"
   */
  @IsOptional()
  @IsUUID()
  networkId?: string | null;
}

export class ActuatorResponseDto {
  /** @example "7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "5e7a9c1d-3f2b-4a6c-8d0e-2f4a6c8e0b1d" */
  gateId: string;

  /** @example "192.168.1.20" */
  ipAddress: string;

  /**
   * Device network it joins; null when it has none yet.
   * @example "9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f"
   */
  networkId: string | null;

  /** Reported by the device. */
  firmwareVersion: string | null;

  createdAt: Date;

  static from(actuator: Actuator): ActuatorResponseDto {
    return {
      id: actuator.id,
      contractId: actuator.contractId,
      gateId: actuator.gateId,
      ipAddress: actuator.ipAddress,
      networkId: actuator.networkId,
      firmwareVersion: actuator.firmwareVersion,
      createdAt: actuator.createdAt,
    };
  }
}

export class ProvisionedControllerDto {
  /** @example "3f2a9c1d-4e5b-4c6d-8e7f-9a0b1c2d3e4f" */
  controllerId: string;

  /** @example "192.168.1.10" */
  ipAddress: string;

  /**
   * The pair's current key (not rotated), as the provisioning scripts take it.
   * @example "Zb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8q9Vf0r3T1wX5y"
   */
  localKey: string;
}

export class ActuatorProvisioningDto {
  /** @example "7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a" */
  actuatorId: string;

  /** @example "192.168.1.20" */
  ipAddress: string;

  /** The network it joins, password included (ADR-0014). */
  network: NetworkSettingsDto;

  /** The controllers that drive it, with their pair keys, sorted by controller id. */
  controllers: ProvisionedControllerDto[];
}
