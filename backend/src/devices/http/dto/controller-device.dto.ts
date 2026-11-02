import { Transform } from 'class-transformer';
import {
  IsIn,
  IsIP,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  MinLength,
  ValidateIf,
} from 'class-validator';
import {
  CONNECTIVITIES,
  type Connectivity,
  type ControllerDevice,
  type DeviceStatus,
} from '../../domain/controller-device.js';
import type { DeviceLink } from '../../domain/device-link.js';
import { NetworkSettingsDto } from './device-network.dto.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;
const emptyToNull = ({ value }: { value: unknown }) =>
  typeof value === 'string' && value.trim() === '' ? null : trim({ value });

export class CreateControllerDto {
  /**
   * Shown in the CMS. Unique within the contract.
   * @example "Lobby"
   */
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(60)
  name: string;

  /**
   * Notes for technicians, e.g. where it is installed.
   * @example "Behind the concierge desk panel"
   */
  @IsOptional()
  @Transform(emptyToNull)
  @IsString()
  @MaxLength(500)
  description?: string | null;

  /**
   * Static IPv4 address on the site's network, set in the firmware. Unique among the
   * contract's controllers and actuators.
   * @example "192.168.1.10"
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

  /** `online`: BLE and remote opening over the internet. `ble_only`: BLE only. */
  @IsIn(CONNECTIVITIES)
  connectivity: Connectivity;
}

/** Every field is optional. Send `description: null` to clear it. */
export class UpdateControllerDto {
  /** @example "Lobby" */
  @ValidateIf((dto: UpdateControllerDto) => dto.name !== undefined)
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(60)
  name?: string;

  /** @example "Behind the concierge desk panel" */
  @IsOptional()
  @Transform(emptyToNull)
  @IsString()
  @MaxLength(500)
  description?: string | null;

  /** @example "192.168.1.10" */
  @ValidateIf((dto: UpdateControllerDto) => dto.ipAddress !== undefined)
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

  /** Changing it to `online` assigns an MQTT thing name; to `ble_only` removes it. */
  @ValidateIf((dto: UpdateControllerDto) => dto.connectivity !== undefined)
  @IsIn(CONNECTIVITIES)
  connectivity?: Connectivity;
}

export class ControllerResponseDto {
  /** @example "3f2a9c1d-4e5b-4c6d-8e7f-9a0b1c2d3e4f" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "Lobby" */
  name: string;

  /** @example "Behind the concierge desk panel" */
  description: string | null;

  /** @example "192.168.1.10" */
  ipAddress: string;

  /**
   * Device network it joins; null when it has none yet.
   * @example "9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f"
   */
  networkId: string | null;

  /**
   * Name the controller advertises over BLE. Generated.
   * @example "BLUTY-3F2A9C1D4E5B"
   */
  bleName: string;

  connectivity: Connectivity;

  /**
   * MQTT thing name, only for `online` controllers. Generated.
   * @example "bluty-3f2a9c1d-4e5b-4c6d-8e7f-9a0b1c2d3e4f"
   */
  thingName: string | null;

  /** Reported by the device. */
  firmwareVersion: string | null;

  /**
   * Last known MQTT connection state: `online` while it sends heartbeats, `offline` after its
   * Last Will or three missed heartbeats (3 minutes).
   */
  status: DeviceStatus;

  /** Time of its last heartbeat. */
  lastSeenAt: Date | null;

  /**
   * Wi-Fi signal in dBm from its last heartbeat, -127 to 0 (closer to 0 is better).
   * @example -61
   */
  rssi: number | null;

  createdAt: Date;

  static from(controller: ControllerDevice): ControllerResponseDto {
    return {
      id: controller.id,
      contractId: controller.contractId,
      name: controller.name,
      description: controller.description,
      ipAddress: controller.ipAddress,
      networkId: controller.networkId,
      bleName: controller.bleName,
      connectivity: controller.connectivity,
      thingName: controller.thingName,
      firmwareVersion: controller.firmwareVersion,
      status: controller.status,
      lastSeenAt: controller.lastSeenAt,
      rssi: controller.rssi,
      createdAt: controller.createdAt,
    };
  }
}

export class ControllerWithSecretDto extends ControllerResponseDto {
  /**
   * Secret for the BLE challenge–response, to provision on the ESP32. Shown now; later only
   * through `POST …/provisioning`, with the caller's password (ADR-0013).
   * @example "q9Vf0r3T1wX5yZb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8"
   */
  secret: string;
}

export class ProvisioningRequestDto {
  /** The caller's own password: reading a secret needs more than an open session. */
  @IsString()
  @MinLength(1)
  @MaxLength(128)
  currentPassword: string;
}

export class ProvisionedActuatorDto {
  /** @example "7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a" */
  actuatorId: string;

  /** @example "6f1c0000-0000-4000-8000-000000000001" */
  gateId: string;

  /** @example "192.168.1.20" */
  ipAddress: string;

  /**
   * The pair's current key (not rotated), as the provisioning scripts take it.
   * @example "Zb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8q9Vf0r3T1wX5y"
   */
  localKey: string;
}

export class ProvisioningDto {
  /** @example "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab" */
  controllerId: string;

  /**
   * The current secret (not rotated): unpadded base64url, as `tools/provision.py` reads it from this JSON.
   * @example "q9Vf0r3T1wX5yZb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8"
   */
  secret: string;

  /**
   * `online` controllers need the MQTT settings (broker, certificate, key, CA), which
   * `tools/provision.py` takes as flags; `ble_only` ones refuse them.
   */
  connectivity: Connectivity;

  /**
   * Gates of the actuators it's linked to, sorted: the same ones phones get from sync.
   * @example ["6f1c0000-0000-4000-8000-000000000001"]
   */
  gateIds: string[];

  /** @example "192.168.1.10" */
  ipAddress: string;

  /** The network it joins, password included (ADR-0014). */
  network: NetworkSettingsDto;

  /** Its linked actuators with their pair keys, sorted by gate id. */
  actuators: ProvisionedActuatorDto[];
}

export class SecretDto {
  /**
   * The new secret. Shown only now.
   * @example "q9Vf0r3T1wX5yZb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8"
   */
  secret: string;
}

export class DeviceLinkDto {
  /** @example "7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a" */
  actuatorId: string;

  createdAt: Date;

  static from(link: DeviceLink): DeviceLinkDto {
    return { actuatorId: link.actuatorId, createdAt: link.createdAt };
  }
}

export class DeviceLinkWithKeyDto extends DeviceLinkDto {
  /**
   * Key for the challenge–response between this controller and this actuator, to provision
   * on both. Shown now; later only through provisioning data, with the caller's password
   * (ADR-0014).
   * @example "Zb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8q9Vf0r3T1wX5y"
   */
  localKey: string;
}

export class LocalKeyDto {
  /**
   * The new key for the pair. Shown only now.
   * @example "Zb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8q9Vf0r3T1wX5y"
   */
  localKey: string;
}
