import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import {
  UnitLabelTakenError,
  UnitNotFoundError,
} from '../../domain/unit-errors.js';
import {
  createUnitsTestKit,
  type UnitsTestKit,
} from '../testing/in-memory-units.js';
import {
  CreateUnitUseCase,
  DeleteUnitUseCase,
  ListUnitsUseCase,
  RenameUnitUseCase,
} from './unit.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('unit use cases', () => {
  let kit: UnitsTestKit;
  let create: CreateUnitUseCase;
  let list: ListUnitsUseCase;
  let rename: RenameUnitUseCase;
  let remove: DeleteUnitUseCase;

  beforeEach(async () => {
    kit = await createUnitsTestKit();
    create = new CreateUnitUseCase(kit.unitOfWork);
    list = new ListUnitsUseCase(kit.contracts, kit.units);
    rename = new RenameUnitUseCase(kit.unitOfWork);
    remove = new DeleteUnitUseCase(kit.unitOfWork, kit.clock);
  });

  it('creates a unit with a trimmed label and audits it', async () => {
    const created = await create.execute(actor, kit.contract.id, '  V1 ');

    expect(created).toMatchObject({ contractId: kit.contract.id, label: 'V1' });
    expect(kit.audit.entries).toEqual([
      expect.objectContaining({
        actorId: actor.id,
        action: 'unit.create',
        entityId: created.id,
      }),
    ]);
  });

  it('rejects a label already used by an active unit of the same contract', async () => {
    await create.execute(actor, kit.contract.id, 'V1');

    await expect(
      create.execute(actor, kit.contract.id, 'V1'),
    ).rejects.toBeInstanceOf(UnitLabelTakenError);
    expect(kit.audit.entries).toHaveLength(1);
  });

  it('allows reusing the label of a deleted unit, and the same label in another contract', async () => {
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

  it('lists active units ordered by label', async () => {
    await create.execute(actor, kit.contract.id, 'B');
    const deleted = await create.execute(actor, kit.contract.id, 'C');
    await create.execute(actor, kit.contract.id, 'A');
    await remove.execute(actor, kit.contract.id, deleted.id);

    const result = await list.execute(kit.contract.id);

    expect(result.map((row) => row.label)).toEqual(['A', 'B']);
  });

  it('renames, allowing its own label and rejecting another active one', async () => {
    const a = await create.execute(actor, kit.contract.id, 'A');
    await create.execute(actor, kit.contract.id, 'B');

    await expect(
      rename.execute(actor, kit.contract.id, a.id, 'A'),
    ).resolves.toMatchObject({ label: 'A' });
    await expect(
      rename.execute(actor, kit.contract.id, a.id, 'B'),
    ).rejects.toBeInstanceOf(UnitLabelTakenError);
    await rename.execute(actor, kit.contract.id, a.id, 'A2');
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'unit.update',
      before: expect.objectContaining({ label: 'A' }),
      after: expect.objectContaining({ label: 'A2' }),
    });
  });

  it('soft-deletes and audits', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');

    await remove.execute(actor, kit.contract.id, created.id);

    expect(kit.units.rows.get(created.id)?.deletedAt).toEqual(kit.clock.now());
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'unit.delete',
      entityId: created.id,
    });
  });

  it('does not find a unit through another contract', async () => {
    const created = await create.execute(actor, kit.contract.id, 'V1');
    const other = await kit.contracts.create({
      ...kit.contract,
      name: 'Other',
    });

    await expect(
      rename.execute(actor, other.id, created.id, 'X'),
    ).rejects.toBeInstanceOf(UnitNotFoundError);
    await expect(
      remove.execute(actor, other.id, created.id),
    ).rejects.toBeInstanceOf(UnitNotFoundError);
  });

  it('makes units of a deleted contract inaccessible', async () => {
    const existing = await create.execute(actor, kit.contract.id, 'V1');
    await kit.contracts.softDelete(kit.contract.id, kit.clock.now());

    await expect(list.execute(kit.contract.id)).rejects.toBeInstanceOf(
      ContractNotFoundError,
    );
    await expect(
      create.execute(actor, kit.contract.id, 'V2'),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
    await expect(
      rename.execute(actor, kit.contract.id, existing.id, 'V3'),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
    await expect(
      remove.execute(actor, kit.contract.id, existing.id),
    ).rejects.toBeInstanceOf(ContractNotFoundError);
  });
});
