import { Transform } from 'class-transformer';
import {
  IsIP,
  IsString,
  Matches,
  MaxLength,
  MinLength,
  ValidateBy,
  ValidateIf,
} from 'class-validator';
import { isSsid, type DeviceNetwork } from '../../domain/device-network.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** A WPA2-PSK passphrase: 8 to 63 printable ASCII characters. */
const WPA2_PASSPHRASE = /^[\x20-\x7E]{8,63}$/;
const WPA2_MESSAGE = 'password must be 8 to 63 printable ASCII characters';

/** 1 to 32 bytes in UTF-8, no control characters (see `isSsid`). */
const IsSsid = () =>
  ValidateBy({
    name: 'isSsid',
    validator: {
      validate: (value: unknown) => typeof value === 'string' && isSsid(value),
      defaultMessage: () =>
        'ssid must be 1 to 32 bytes in UTF-8, without control characters',
    },
  });

export class CreateDeviceNetworkDto {
  /**
   * Shown in the CMS. Unique within the contract.
   * @example "Building"
   */
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(60)
  name: string;

  /**
   * The Wi-Fi network's name, as the devices will look for it.
   * @example "bluty-building"
   */
  @IsString()
  @IsSsid()
  ssid: string;

  /**
   * WPA2 passphrase. Stored encrypted; never returned but through `POST …/password` and
   * provisioning data, with the caller's password.
   * @example "correct-horse-battery"
   */
  @IsString()
  @Matches(WPA2_PASSPHRASE, { message: WPA2_MESSAGE })
  password: string;

  /**
   * Contiguous IPv4 netmask.
   * @example "255.255.255.0"
   */
  @IsIP('4')
  netmask: string;

  /**
   * A host of the network it defines with the netmask. Devices' IPs must be other hosts
   * of the same network.
   * @example "192.168.1.1"
   */
  @IsIP('4')
  gateway: string;
}

/**
 * Every field is optional. The password is replaced only when sent. A new netmask or
 * gateway must keep every device anchored to the network inside it.
 */
export class UpdateDeviceNetworkDto {
  /** @example "Building" */
  @ValidateIf((dto: UpdateDeviceNetworkDto) => dto.name !== undefined)
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(60)
  name?: string;

  /** @example "bluty-building" */
  @ValidateIf((dto: UpdateDeviceNetworkDto) => dto.ssid !== undefined)
  @IsString()
  @IsSsid()
  ssid?: string;

  /** @example "correct-horse-battery" */
  @ValidateIf((dto: UpdateDeviceNetworkDto) => dto.password !== undefined)
  @IsString()
  @Matches(WPA2_PASSPHRASE, { message: WPA2_MESSAGE })
  password?: string;

  /** @example "255.255.255.0" */
  @ValidateIf((dto: UpdateDeviceNetworkDto) => dto.netmask !== undefined)
  @IsIP('4')
  netmask?: string;

  /** @example "192.168.1.1" */
  @ValidateIf((dto: UpdateDeviceNetworkDto) => dto.gateway !== undefined)
  @IsIP('4')
  gateway?: string;
}

/** Never includes the password. */
export class DeviceNetworkResponseDto {
  /** @example "9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /** @example "Building" */
  name: string;

  /** @example "bluty-building" */
  ssid: string;

  /** @example "255.255.255.0" */
  netmask: string;

  /** @example "192.168.1.1" */
  gateway: string;

  createdAt: Date;

  updatedAt: Date;

  static from(network: DeviceNetwork): DeviceNetworkResponseDto {
    return {
      id: network.id,
      contractId: network.contractId,
      name: network.name,
      ssid: network.ssid,
      netmask: network.netmask,
      gateway: network.gateway,
      createdAt: network.createdAt,
      updatedAt: network.updatedAt,
    };
  }
}

export class NetworkPasswordDto {
  /**
   * The network's Wi-Fi password.
   * @example "correct-horse-battery"
   */
  password: string;
}

/** What a device needs to join its network, password included. */
export class NetworkSettingsDto {
  /** @example "bluty-building" */
  ssid: string;

  /** @example "correct-horse-battery" */
  password: string;

  /** @example "255.255.255.0" */
  netmask: string;

  /** @example "192.168.1.1" */
  gateway: string;
}
