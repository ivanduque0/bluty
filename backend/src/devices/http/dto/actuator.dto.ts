import { IsIP, IsUUID } from 'class-validator';
import type { Actuator } from '../../domain/actuator.js';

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
}

export class UpdateActuatorDto {
  /** @example "192.168.1.21" */
  @IsIP('4')
  ipAddress: string;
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

  /** Reported by the device. */
  firmwareVersion: string | null;

  createdAt: Date;

  static from(actuator: Actuator): ActuatorResponseDto {
    return {
      id: actuator.id,
      contractId: actuator.contractId,
      gateId: actuator.gateId,
      ipAddress: actuator.ipAddress,
      firmwareVersion: actuator.firmwareVersion,
      createdAt: actuator.createdAt,
    };
  }
}
