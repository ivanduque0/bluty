import { randomUUID } from 'node:crypto';
import {
  InMemoryContractRepository,
  seedContract,
} from '../../../contracts/application/testing/in-memory-contracts.js';
import { InMemoryGateRepository } from '../../../gates/application/testing/in-memory-gates.js';
import { FakeSecretCipher } from '../../../shared/testing/fake-secret-cipher.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import type { Actuator } from '../../domain/actuator.js';
import type { ControllerDevice } from '../../domain/controller-device.js';
import type { DeviceLink } from '../../domain/device-link.js';
import type { DeviceNetwork } from '../../domain/device-network.js';
import {
  ActuatorRepository,
  type ActuatorChanges,
} from '../ports/actuator.repository.js';
import {
  ControllerDeviceRepository,
  type ControllerChanges,
  type NewControllerDevice,
} from '../ports/controller-device.repository.js';
import {
  ControllerStatusRepository,
  type Heartbeat,
} from '../ports/controller-status.repository.js';
import { DeviceLinkRepository } from '../ports/device-link.repository.js';
import {
  DeviceNetworkRepository,
  type DeviceNetworkChanges,
  type NewDeviceNetwork,
} from '../ports/device-network.repository.js';
import {
  ContractLock,
  DevicesUnitOfWork,
  type DevicesTransaction,
} from '../ports/devices-unit-of-work.js';

/** In-memory adapters for unit-testing devices use cases without a database. */

type StoredController = ControllerDevice & { secretEncrypted: string };
type StoredLink = DeviceLink & { localKeyEncrypted: string };
type StoredNetwork = DeviceNetwork & { passwordEncrypted: string };

const linkKey = (controllerId: string, actuatorId: string) =>
  `${controllerId}/${actuatorId}`;

export class InMemoryDeviceLinkRepository extends DeviceLinkRepository {
  rows = new Map<string, StoredLink>();

  constructor(private readonly clock: FixedClock) {
    super();
  }

  find(controllerId: string, actuatorId: string): Promise<DeviceLink | null> {
    const row = this.rows.get(linkKey(controllerId, actuatorId));
    return Promise.resolve(row ? withoutKey(row) : null);
  }

  listForController(controllerId: string): Promise<DeviceLink[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((l) => l.controllerId === controllerId)
        .map(withoutKey),
    );
  }

  listForActuator(actuatorId: string): Promise<DeviceLink[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((l) => l.actuatorId === actuatorId)
        .map(withoutKey),
    );
  }

  findKeyEncrypted(
    controllerId: string,
    actuatorId: string,
  ): Promise<string | null> {
    return Promise.resolve(
      this.rows.get(linkKey(controllerId, actuatorId))?.localKeyEncrypted ??
        null,
    );
  }

  create(link: {
    controllerId: string;
    actuatorId: string;
    localKeyEncrypted: string;
  }): Promise<DeviceLink> {
    const created = { ...link, createdAt: this.clock.now() };
    this.rows.set(linkKey(link.controllerId, link.actuatorId), created);
    return Promise.resolve(withoutKey(created));
  }

  replaceKey(
    controllerId: string,
    actuatorId: string,
    localKeyEncrypted: string,
  ): Promise<void> {
    const key = linkKey(controllerId, actuatorId);
    this.rows.set(key, { ...this.rows.get(key)!, localKeyEncrypted });
    return Promise.resolve();
  }

  delete(controllerId: string, actuatorId: string): Promise<void> {
    this.rows.delete(linkKey(controllerId, actuatorId));
    return Promise.resolve();
  }

  /** Mirrors ON DELETE CASCADE. */
  deleteWhere(predicate: (link: StoredLink) => boolean): void {
    for (const [key, link] of this.rows) {
      if (predicate(link)) this.rows.delete(key);
    }
  }
}

export class InMemoryControllerDeviceRepository extends ControllerDeviceRepository {
  rows = new Map<string, StoredController>();

  constructor(
    private readonly links: InMemoryDeviceLinkRepository,
    private readonly clock: FixedClock,
  ) {
    super();
  }

  findById(contractId: string, id: string): Promise<ControllerDevice | null> {
    const row = this.rows.get(id);
    return Promise.resolve(
      row && row.contractId === contractId ? withoutSecret(row) : null,
    );
  }

  listByContract(contractId: string): Promise<ControllerDevice[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.contractId === contractId)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(withoutSecret),
    );
  }

  listByNetwork(networkId: string): Promise<ControllerDevice[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.networkId === networkId)
        .map(withoutSecret),
    );
  }

  existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some(
        (r) =>
          r.contractId === contractId && r.name === name && r.id !== exceptId,
      ),
    );
  }

  existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some(
        (r) =>
          r.contractId === contractId &&
          r.ipAddress === ipAddress &&
          r.id !== exceptId,
      ),
    );
  }

  create(controller: NewControllerDevice): Promise<ControllerDevice> {
    const created: StoredController = {
      ...controller,
      firmwareVersion: null,
      status: 'offline',
      lastSeenAt: null,
      rssi: null,
      createdAt: this.clock.now(),
    };
    this.rows.set(created.id, created);
    return Promise.resolve(withoutSecret(created));
  }

  update(id: string, changes: ControllerChanges): Promise<ControllerDevice> {
    const updated = { ...this.rows.get(id)!, ...changes };
    this.rows.set(id, updated);
    return Promise.resolve(withoutSecret(updated));
  }

  replaceSecret(id: string, secretEncrypted: string): Promise<void> {
    this.rows.set(id, { ...this.rows.get(id)!, secretEncrypted });
    return Promise.resolve();
  }

  findSecretEncrypted(id: string): Promise<string | null> {
    return Promise.resolve(this.rows.get(id)?.secretEncrypted ?? null);
  }

  delete(id: string): Promise<void> {
    this.rows.delete(id);
    this.links.deleteWhere((link) => link.controllerId === id);
    return Promise.resolve();
  }
}

/** Writes the same rows as the controller repository it's given. */
export class InMemoryControllerStatusRepository extends ControllerStatusRepository {
  constructor(
    private readonly controllers: InMemoryControllerDeviceRepository,
  ) {
    super();
  }

  markOnline(id: string, heartbeat: Heartbeat): Promise<boolean> {
    const row = this.onlineRow(id);
    if (row) {
      this.controllers.rows.set(id, {
        ...row,
        status: 'online',
        lastSeenAt: heartbeat.seenAt,
        firmwareVersion: heartbeat.firmwareVersion ?? row.firmwareVersion,
        rssi: heartbeat.rssi ?? row.rssi,
      });
    }
    return Promise.resolve(row !== undefined);
  }

  markOffline(id: string): Promise<boolean> {
    const row = this.onlineRow(id);
    if (row) this.controllers.rows.set(id, { ...row, status: 'offline' });
    return Promise.resolve(row !== undefined);
  }

  markSilentOffline(cutoff: Date): Promise<number> {
    let count = 0;
    for (const row of this.controllers.rows.values()) {
      if (
        row.status === 'online' &&
        (row.lastSeenAt === null || row.lastSeenAt < cutoff)
      ) {
        this.controllers.rows.set(row.id, { ...row, status: 'offline' });
        count++;
      }
    }
    return Promise.resolve(count);
  }

  private onlineRow(id: string): StoredController | undefined {
    const row = this.controllers.rows.get(id);
    return row?.connectivity === 'online' ? row : undefined;
  }
}

export class InMemoryActuatorRepository extends ActuatorRepository {
  rows = new Map<string, Actuator>();

  constructor(
    private readonly gates: InMemoryGateRepository,
    private readonly links: InMemoryDeviceLinkRepository,
    private readonly clock: FixedClock,
  ) {
    super();
  }

  findById(contractId: string, id: string): Promise<Actuator | null> {
    const row = this.rows.get(id);
    return Promise.resolve(row && row.contractId === contractId ? row : null);
  }

  listByContract(contractId: string): Promise<Actuator[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.contractId === contractId)
        .sort((a, b) => a.ipAddress.localeCompare(b.ipAddress)),
    );
  }

  listByNetwork(networkId: string): Promise<Actuator[]> {
    return Promise.resolve(
      [...this.rows.values()].filter((row) => row.networkId === networkId),
    );
  }

  existsIpAddress(
    contractId: string,
    ipAddress: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some(
        (r) =>
          r.contractId === contractId &&
          r.ipAddress === ipAddress &&
          r.id !== exceptId,
      ),
    );
  }

  create(input: {
    contractId: string;
    gateId: string;
    ipAddress: string;
    networkId: string | null;
  }): Promise<Actuator> {
    const created: Actuator = {
      ...input,
      id: randomUUID(),
      firmwareVersion: null,
      createdAt: this.clock.now(),
    };
    this.rows.set(created.id, created);
    this.gates.withActuator.add(input.gateId);
    return Promise.resolve(created);
  }

  update(id: string, changes: ActuatorChanges): Promise<Actuator> {
    const updated = { ...this.rows.get(id)!, ...changes };
    this.rows.set(id, updated);
    return Promise.resolve(updated);
  }

  delete(id: string): Promise<void> {
    const actuator = this.rows.get(id)!;
    this.rows.delete(id);
    this.gates.withActuator.delete(actuator.gateId);
    this.links.deleteWhere((link) => link.actuatorId === id);
    return Promise.resolve();
  }
}

export class InMemoryDeviceNetworkRepository extends DeviceNetworkRepository {
  rows = new Map<string, StoredNetwork>();

  constructor(private readonly clock: FixedClock) {
    super();
  }

  findById(contractId: string, id: string): Promise<DeviceNetwork | null> {
    const row = this.rows.get(id);
    return Promise.resolve(
      row && row.contractId === contractId ? withoutPassword(row) : null,
    );
  }

  listByContract(contractId: string): Promise<DeviceNetwork[]> {
    return Promise.resolve(
      [...this.rows.values()]
        .filter((row) => row.contractId === contractId)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(withoutPassword),
    );
  }

  existsName(
    contractId: string,
    name: string,
    exceptId?: string,
  ): Promise<boolean> {
    return Promise.resolve(
      [...this.rows.values()].some(
        (r) =>
          r.contractId === contractId && r.name === name && r.id !== exceptId,
      ),
    );
  }

  create(network: NewDeviceNetwork): Promise<DeviceNetwork> {
    const created: StoredNetwork = {
      ...network,
      id: randomUUID(),
      createdAt: this.clock.now(),
      updatedAt: this.clock.now(),
    };
    this.rows.set(created.id, created);
    return Promise.resolve(withoutPassword(created));
  }

  update(id: string, changes: DeviceNetworkChanges): Promise<DeviceNetwork> {
    const updated = {
      ...this.rows.get(id)!,
      ...changes,
      updatedAt: this.clock.now(),
    };
    this.rows.set(id, updated);
    return Promise.resolve(withoutPassword(updated));
  }

  findPasswordEncrypted(id: string): Promise<string | null> {
    return Promise.resolve(this.rows.get(id)?.passwordEncrypted ?? null);
  }

  delete(id: string): Promise<void> {
    this.rows.delete(id);
    return Promise.resolve();
  }
}

/** Records which contracts were locked; real locking is covered by the e2e tests. */
export class InMemoryContractLock extends ContractLock {
  readonly locked: string[] = [];

  lock(contractId: string): Promise<void> {
    this.locked.push(contractId);
    return Promise.resolve();
  }
}

type InMemoryDevicesTransaction = DevicesTransaction & {
  gates: InMemoryGateRepository;
  controllers: InMemoryControllerDeviceRepository;
  actuators: InMemoryActuatorRepository;
  links: InMemoryDeviceLinkRepository;
  networks: InMemoryDeviceNetworkRepository;
  audit: InMemoryAuditTrail;
};

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryDevicesUnitOfWork extends DevicesUnitOfWork {
  constructor(private readonly tx: InMemoryDevicesTransaction) {
    super();
  }

  async run<T>(work: (tx: DevicesTransaction) => Promise<T>): Promise<T> {
    const { controllers, actuators, links, networks, gates, audit } = this.tx;
    const saved = {
      controllers: new Map(controllers.rows),
      actuators: new Map(actuators.rows),
      links: new Map(links.rows),
      networks: new Map(networks.rows),
      withActuator: [...gates.withActuator],
      audit: [...audit.entries],
    };
    try {
      return await work(this.tx);
    } catch (error) {
      controllers.rows = saved.controllers;
      actuators.rows = saved.actuators;
      links.rows = saved.links;
      networks.rows = saved.networks;
      gates.withActuator.clear();
      for (const id of saved.withActuator) gates.withActuator.add(id);
      audit.entries.splice(0, Infinity, ...saved.audit);
      throw error;
    }
  }
}

/** A contract with two gates ("Main gate", "Side door"), wired with in-memory adapters. */
export async function createDevicesTestKit() {
  const clock = new FixedClock();
  const contracts = new InMemoryContractRepository(new Map(), clock);
  const gates = new InMemoryGateRepository(new Map(), clock);
  const links = new InMemoryDeviceLinkRepository(clock);
  const controllers = new InMemoryControllerDeviceRepository(links, clock);
  const statuses = new InMemoryControllerStatusRepository(controllers);
  const actuators = new InMemoryActuatorRepository(gates, links, clock);
  const networks = new InMemoryDeviceNetworkRepository(clock);
  const contractLock = new InMemoryContractLock();
  const audit = new InMemoryAuditTrail();
  const cipher = new FakeSecretCipher();
  const unitOfWork = new InMemoryDevicesUnitOfWork({
    contracts,
    contractLock,
    gates,
    controllers,
    actuators,
    links,
    networks,
    audit,
  });

  const contract = await seedContract(contracts);
  const mainGate = await gates.create({
    contractId: contract.id,
    name: 'Main gate',
    type: 'vehicle',
  });
  const sideDoor = await gates.create({
    contractId: contract.id,
    name: 'Side door',
    type: 'pedestrian',
  });

  return {
    clock,
    contracts,
    gates,
    links,
    controllers,
    statuses,
    actuators,
    networks,
    contractLock,
    audit,
    cipher,
    unitOfWork,
    contract,
    gate: { main: mainGate, side: sideDoor },
  };
}

export type DevicesTestKit = Awaited<ReturnType<typeof createDevicesTestKit>>;

/** 192.168.1.0/24 with gateway .1 by default; its password is "wifi-pass-123". */
export function seedNetwork(
  kit: DevicesTestKit,
  overrides: Partial<NewDeviceNetwork> = {},
): Promise<DeviceNetwork> {
  return kit.networks.create({
    contractId: kit.contract.id,
    name: 'Building',
    ssid: 'bluty-building',
    passwordEncrypted: kit.cipher.encrypt('wifi-pass-123'),
    netmask: '255.255.255.0',
    gateway: '192.168.1.1',
    ...overrides,
  });
}

function withoutSecret(row: StoredController): ControllerDevice {
  const { secretEncrypted: _secret, ...controller } = row;
  return controller;
}

function withoutKey(
  row: DeviceLink & { localKeyEncrypted?: string },
): DeviceLink {
  const { localKeyEncrypted: _key, ...link } = row;
  return link;
}

function withoutPassword(row: StoredNetwork): DeviceNetwork {
  const { passwordEncrypted: _password, ...network } = row;
  return network;
}
