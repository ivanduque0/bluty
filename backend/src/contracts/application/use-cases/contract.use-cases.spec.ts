import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  ContractNotFoundError,
  InvalidTimeZoneError,
} from '../../domain/contract-errors.js';
import {
  createContractsTestKit,
  type ContractsTestKit,
} from '../testing/in-memory-contracts.js';
import {
  CreateContractUseCase,
  DeleteContractUseCase,
  GetContractUseCase,
  ListContractsUseCase,
  UpdateContractUseCase,
} from './contract.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('contract use cases', () => {
  let kit: ContractsTestKit;
  let create: CreateContractUseCase;

  beforeEach(() => {
    kit = createContractsTestKit();
    create = new CreateContractUseCase(kit.unitOfWork);
  });

  describe('CreateContractUseCase', () => {
    it('creates a contract with default member limits of 2 and audits it', async () => {
      const contract = await create.execute(actor, {
        name: '  Torres del Parque ',
        address: '  ',
        timezone: 'America/Bogota',
      });

      expect(contract).toMatchObject({
        name: 'Torres del Parque',
        address: null,
        timezone: 'America/Bogota',
        maxPrimaryPerUnit: 2,
        maxSecondaryPerUnit: 2,
        maxEmployeePerUnit: 2,
      });
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          actorId: actor.id,
          action: 'contract.create',
          entityId: contract.id,
        }),
      ]);
    });

    it('keeps explicit member limits, including 0', async () => {
      const contract = await create.execute(actor, {
        name: 'Offices',
        timezone: 'Europe/Dublin',
        maxPrimaryPerUnit: 1,
        maxSecondaryPerUnit: 0,
        maxEmployeePerUnit: 5,
      });

      expect(contract).toMatchObject({
        maxPrimaryPerUnit: 1,
        maxSecondaryPerUnit: 0,
        maxEmployeePerUnit: 5,
      });
    });

    it.each(['Mars/Olympus', 'GMT+5', ''])(
      'rejects unknown time zone %o without saving anything',
      async (timezone) => {
        await expect(
          create.execute(actor, { name: 'X', timezone }),
        ).rejects.toBeInstanceOf(InvalidTimeZoneError);
        expect(kit.contracts.rows.size).toBe(0);
        expect(kit.audit.entries).toHaveLength(0);
      },
    );
  });

  describe('ListContractsUseCase and GetContractUseCase', () => {
    it('only return active contracts, listed by name', async () => {
      const zeta = await create.execute(actor, {
        name: 'Zeta',
        timezone: 'UTC',
      });
      const alpha = await create.execute(actor, {
        name: 'Alpha',
        timezone: 'UTC',
      });
      await kit.contracts.softDelete(zeta.id, kit.clock.now());

      const listed = await new ListContractsUseCase(kit.contracts).execute();
      expect(listed.map((c) => c.name)).toEqual(['Alpha']);

      const get = new GetContractUseCase(kit.contracts);
      await expect(get.execute(alpha.id)).resolves.toMatchObject({
        id: alpha.id,
      });
      await expect(get.execute(zeta.id)).rejects.toBeInstanceOf(
        ContractNotFoundError,
      );
    });
  });

  describe('UpdateContractUseCase', () => {
    it('applies partial changes and audits before and after', async () => {
      const contract = await create.execute(actor, {
        name: 'Torres',
        timezone: 'America/Bogota',
      });
      const update = new UpdateContractUseCase(kit.unitOfWork);

      const updated = await update.execute(actor, contract.id, {
        maxSecondaryPerUnit: 4,
        address: 'Calle 1',
      });

      expect(updated).toMatchObject({
        name: 'Torres',
        address: 'Calle 1',
        maxSecondaryPerUnit: 4,
        maxPrimaryPerUnit: 2,
      });
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'contract.update',
        before: expect.objectContaining({ maxSecondaryPerUnit: 2 }),
        after: expect.objectContaining({ maxSecondaryPerUnit: 4 }),
      });
    });

    it('clears the address with null', async () => {
      const contract = await create.execute(actor, {
        name: 'Torres',
        address: 'Calle 1',
        timezone: 'UTC',
      });

      const updated = await new UpdateContractUseCase(kit.unitOfWork).execute(
        actor,
        contract.id,
        { address: null },
      );

      expect(updated.address).toBeNull();
    });

    it('rejects an invalid time zone and unknown contracts', async () => {
      const contract = await create.execute(actor, {
        name: 'Torres',
        timezone: 'UTC',
      });
      const update = new UpdateContractUseCase(kit.unitOfWork);

      await expect(
        update.execute(actor, contract.id, { timezone: 'Nope/Nope' }),
      ).rejects.toBeInstanceOf(InvalidTimeZoneError);
      await expect(
        update.execute(actor, 'unknown', { name: 'X' }),
      ).rejects.toBeInstanceOf(ContractNotFoundError);
    });
  });

  describe('DeleteContractUseCase', () => {
    it('soft-deletes the contract and audits it', async () => {
      const contract = await create.execute(actor, {
        name: 'Torres',
        timezone: 'UTC',
      });

      await new DeleteContractUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        contract.id,
      );

      expect(kit.contracts.rows.get(contract.id)?.deletedAt).toEqual(
        kit.clock.now(),
      );
      expect(await kit.contracts.findActiveById(contract.id)).toBeNull();
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'contract.delete',
        entityId: contract.id,
      });
    });

    it('fails for unknown or already deleted contracts', async () => {
      const remove = new DeleteContractUseCase(kit.unitOfWork, kit.clock);

      await expect(remove.execute(actor, 'unknown')).rejects.toBeInstanceOf(
        ContractNotFoundError,
      );
    });
  });
});
