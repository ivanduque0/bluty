import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import {
  GateHasActuatorError,
  GateNameTakenError,
  GateNotFoundError,
} from '../../domain/gate-errors.js';
import {
  createGatesTestKit,
  type GatesTestKit,
} from '../testing/in-memory-gates.js';
import {
  CreateGateUseCase,
  DeleteGateUseCase,
  ListGatesUseCase,
  UpdateGateUseCase,
} from './gate.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('gate use cases', () => {
  let kit: GatesTestKit;
  let create: CreateGateUseCase;
  let list: ListGatesUseCase;
  let update: UpdateGateUseCase;
  let remove: DeleteGateUseCase;

  beforeEach(async () => {
    kit = await createGatesTestKit();
    create = new CreateGateUseCase(kit.unitOfWork);
    list = new ListGatesUseCase(kit.contracts, kit.gates);
    update = new UpdateGateUseCase(kit.unitOfWork);
    remove = new DeleteGateUseCase(kit.unitOfWork, kit.clock);
  });

  it('creates a gate with a trimmed name and audits it', async () => {
    const created = await create.execute(actor, kit.contract.id, '  V1 ');

    expect(created).toMatchObject({ contractId: kit.contract.id, name: 'V1' });
    expect(kit.audit.entries).toEqual([
      expect.objectContaining({
        actorId: actor.id,
        action: 'gate.create',
        entityId: created.id,
      }),
    ]);
  });

  it('rejects a name already used by an active gate of the same contract', async () => {
    await create.execute(actor, kit.contract.id, 'V1');

    await expect(
      create.execute(actor, kit.contract.id, 'V1'),
    ).rejects.toBeInstanceOf(GateNameTakenError);
    expect(kit.audit.entries).toHaveLength(1);
  });

  it('allows reusing the name of a deleted gate, and the same name in another contract', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');
    await remove.execute(actor, kit.contract.id, created.id);
    const other = await kit.contracts.create({
      ...kit.contract,
      name: 'Another building',
    });

    await expect(
      create.execute(actor, kit.contract.id, 'V1'),
    ).resolves.toBeDefined();
    await expect(create.execute(actor, other.id, 'V1')).resolves.toBeDefined();
  });

  it('lists active gates ordered by name', async () => {
    await create.execute(actor, kit.contract.id, 'B');
    const deleted = await create.execute(actor, kit.contract.id, 'C');
    await create.execute(actor, kit.contract.id, 'A');
    await remove.execute(actor, kit.contract.id, deleted.id);

    const result = await list.execute(kit.contract.id);

    expect(result.map((row) => row.name)).toEqual(['A', 'B']);
  });

  it('renames, allowing its own name and rejecting another active one', async () => {
    const a = await create.execute(actor, kit.contract.id, 'A');
    await create.execute(actor, kit.contract.id, 'B');

    await expect(
      update.execute(actor, kit.contract.id, a.id, 'A'),
    ).resolves.toMatchObject({ name: 'A' });
    await expect(
      update.execute(actor, kit.contract.id, a.id, 'B'),
    ).rejects.toBeInstanceOf(GateNameTakenError);
    await update.execute(actor, kit.contract.id, a.id, 'A2');
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'gate.update',
      before: expect.objectContaining({ name: 'A' }),
      after: expect.objectContaining({ name: 'A2' }),
    });
  });

  it('creates a vehicle gate unless told it is a pedestrian one', async () => {
    const gate = await create.execute(actor, kit.contract.id, 'Garage');
    const door = await create.execute(
      actor,
      kit.contract.id,
      'Door',
      'pedestrian',
    );

    expect(gate.type).toBe('vehicle');
    expect(door.type).toBe('pedestrian');
    expect(kit.audit.entries.at(-1)).toMatchObject({
      after: expect.objectContaining({ type: 'pedestrian' }),
    });
  });

  it('changes the type, and keeps it when it is not given', async () => {
    const { id } = await create.execute(actor, kit.contract.id, 'Door');

    await update.execute(actor, kit.contract.id, id, 'Door', 'pedestrian');
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'gate.update',
      before: expect.objectContaining({ type: 'vehicle' }),
      after: expect.objectContaining({ type: 'pedestrian' }),
    });

    await expect(
      update.execute(actor, kit.contract.id, id, 'Side door'),
    ).resolves.toMatchObject({ name: 'Side door', type: 'pedestrian' });
  });

  it('soft-deletes and audits', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');

    await remove.execute(actor, kit.contract.id, created.id);

    expect(kit.gates.rows.get(created.id)?.deletedAt).toEqual(kit.clock.now());
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'gate.delete',
      entityId: created.id,
    });
  });

  it('refuses to delete a gate with an actuator installed, locking its row first', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');
    kit.gates.withActuator.add(created.id);

    await expect(
      remove.execute(actor, kit.contract.id, created.id),
    ).rejects.toBeInstanceOf(GateHasActuatorError);
    expect(kit.gates.locked).toEqual([created.id]);
    expect(kit.gates.rows.get(created.id)?.deletedAt).toBeNull();
    expect(kit.audit.entries.at(-1)?.action).toBe('gate.create');
  });

  it('does not find a gate through another contract', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');
    const other = await kit.contracts.create({
      ...kit.contract,
      name: 'Other',
    });

    await expect(
      update.execute(actor, other.id, created.id, 'X'),
    ).rejects.toBeInstanceOf(GateNotFoundError);
    await expect(
      remove.execute(actor, other.id, created.id),
    ).rejects.toBeInstanceOf(GateNotFoundError);
  });

  it('makes gates of a deleted contract inaccessible', async () => {
    const existing = await create.execute(actor, kit.contract.id, 'V1');
    await kit.contracts.softDelete(kit.contract.id, kit.clock.now());

    await expect(list.execute(kit.contract.id)).rejects.toBeInstanceOf(
      ContractNotFoundError,
    );
    await expect(
      create.execute(actor, kit.contract.id, 'V2'),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
    await expect(
      update.execute(actor, kit.contract.id, existing.id, 'V3'),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
    await expect(
      remove.execute(actor, kit.contract.id, existing.id),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
  });
});
