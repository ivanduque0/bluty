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
import { ActuatorRepository } from '../ports/actuator.repository.js';
import {
  ControllerDeviceRepository,
  type ControllerChanges,
  type NewControllerDevice,
} from '../ports/controller-device.repository.js';
import { DeviceLinkRepository } from '../ports/device-link.repository.js';
import {
  ContractLock,
  DevicesUnitOfWork,
  type DevicesTransaction,
} from '../ports/devices-unit-of-work.js';

/** In-memory adapters for unit-testing devices use cases without a database. */

type StoredController = ControllerDevice & { secretEncrypted: string };
type StoredLink = DeviceLink & { localKeyEncrypted: string };

const linkKey = (controllerId: string, actuatorId: string) =>
  `${controllerId}/${actuatorId}`;

export class InMemoryDeviceLinkRepository extends DeviceLinkRepository {
  rows = new Map<string, StoredLink>();

  constructor(private readonly clock: FixedClock) {
    super();
  }

  find(controllerId: string, actuatorId: string): Promise<DeviceLink | null> {
    return Promise.resolve(
      this.rows.get(linkKey(controllerId, actuatorId)) ?? null,
    );
  }

  listForController(controllerId: string): Promise<DeviceLink[]> {
    return Promise.resolve(
      [...this.rows.values()].filter((l) => l.controllerId === controllerId),
    );
  }

  create(link: {
    controllerId: string;
    actuatorId: string;
    localKeyEncrypted: string;
  }): Promise<DeviceLink> {
    const created = { ...link, createdAt: this.clock.now() };
    this.rows.set(linkKey(link.controllerId, link.actuatorId), created);
    return Promise.resolve(created);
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

  updateIpAddress(id: string, ipAddress: string): Promise<Actuator> {
    const updated = { ...this.rows.get(id)!, ipAddress };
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
  audit: InMemoryAuditTrail;
};

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryDevicesUnitOfWork extends DevicesUnitOfWork {
  constructor(private readonly tx: InMemoryDevicesTransaction) {
    super();
  }

  async run<T>(work: (tx: DevicesTransaction) => Promise<T>): Promise<T> {
    const { controllers, actuators, links, gates, audit } = this.tx;
    const saved = {
      controllers: new Map(controllers.rows),
      actuators: new Map(actuators.rows),
      links: new Map(links.rows),
      withActuator: [...gates.withActuator],
      audit: [...audit.entries],
    };
    try {
      return await work(this.tx);
    } catch (error) {
      controllers.rows = saved.controllers;
      actuators.rows = saved.actuators;
      links.rows = saved.links;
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
  const actuators = new InMemoryActuatorRepository(gates, links, clock);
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
    audit,
  });

  const contract = await seedContract(contracts);
  const mainGate = await gates.create({
    contractId: contract.id,
    name: 'Main gate',
  });
  const sideDoor = await gates.create({
    contractId: contract.id,
    name: 'Side door',
  });

  return {
    clock,
    contracts,
    gates,
    links,
    controllers,
    actuators,
    contractLock,
    audit,
    cipher,
    unitOfWork,
    contract,
    gate: { main: mainGate, side: sideDoor },
  };
}

export type DevicesTestKit = Awaited<ReturnType<typeof createDevicesTestKit>>;

function withoutSecret(row: StoredController): ControllerDevice {
  const { secretEncrypted: _secret, ...controller } = row;
  return controller;
}
