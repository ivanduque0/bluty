import type { Actor } from '../../../shared/application/actor.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import {
  MemberNotManageableError,
  MembershipNotFoundError,
  NotPrimaryOfUnitError,
  SetByAdministrationError,
} from '../../../memberships/domain/membership-errors.js';
import { UnitNotFoundError } from '../../../units/domain/unit-errors.js';
import {
  CmsOnlyRestrictionLevelError,
  RestrictionNotFoundError,
} from '../../domain/restriction-errors.js';
import {
  createRestrictionsTestKit,
  type RestrictionsTestKit,
} from '../testing/in-memory-restrictions.js';
import {
  GetMemberAccessUseCase,
  LiftGateRestrictionUseCase,
  LiftServiceRestrictionUseCase,
  ListRestrictionsUseCase,
  RestrictGateUseCase,
  RestrictServiceUseCase,
} from './restriction.use-cases.js';

const actor: Actor = { type: 'cms_user', id: 'staff-1' };

describe('restriction use cases', () => {
  let kit: RestrictionsTestKit;
  let restrictGate: RestrictGateUseCase;
  let restrictService: RestrictServiceUseCase;
  let access: GetMemberAccessUseCase;

  beforeEach(async () => {
    kit = await createRestrictionsTestKit();
    restrictGate = new RestrictGateUseCase(kit.unitOfWork);
    restrictService = new RestrictServiceUseCase(kit.unitOfWork);
    access = new GetMemberAccessUseCase(
      kit.contracts,
      kit.units,
      kit.memberships,
      kit.gates,
      kit.restrictions,
    );
  });

  describe('restricting', () => {
    it.each(['contract', 'unit', 'member'] as const)(
      'restricts a gate at %s level, recording who did it, and audits it',
      async (level) => {
        const restriction = await restrictGate.execute(
          actor,
          kit.paths[level],
          kit.gate.main.id,
        );

        expect(restriction).toMatchObject({
          gateId: kit.gate.main.id,
          target: {
            scope: level === 'member' ? 'membership' : level,
          },
          createdByType: 'cms_user',
          createdById: actor.id,
        });
        expect(kit.audit.entries).toEqual([
          expect.objectContaining({
            action: 'gate_restriction.create',
            entityId: restriction.id,
          }),
        ]);
      },
    );

    it('is idempotent: restricting twice keeps one restriction and one audit entry', async () => {
      const first = await restrictService.execute(
        actor,
        kit.paths.unit,
        'remote_open',
      );
      const second = await restrictService.execute(
        actor,
        kit.paths.unit,
        'remote_open',
      );

      expect(second.id).toBe(first.id);
      expect(kit.restrictions.services).toHaveLength(1);
      expect(kit.audit.entries).toHaveLength(1);
    });

    it('rejects gates of another contract or deleted ones', async () => {
      const other = await kit.contracts.create({
        ...kit.contract,
        name: 'Other',
      });
      const foreignGate = await kit.gates.create({
        contractId: other.id,
        name: 'Foreign',
        type: 'vehicle',
      });
      await kit.gates.softDelete(kit.gate.pedestrian.id, kit.clock.now());

      await expect(
        restrictGate.execute(actor, kit.paths.contract, foreignGate.id),
      ).rejects.toBeInstanceOf(GateNotFoundError);
      await expect(
        restrictGate.execute(actor, kit.paths.contract, kit.gate.pedestrian.id),
      ).rejects.toBeInstanceOf(GateNotFoundError);
    });

    it('validates every level of the path', async () => {
      const gate = kit.gate.main.id;

      await expect(
        restrictGate.execute(actor, { contractId: 'nope' }, gate),
      ).rejects.toBeInstanceOf(ContractNotFoundError);
      await expect(
        restrictGate.execute(
          actor,
          { contractId: kit.contract.id, unitId: 'nope' },
          gate,
        ),
      ).rejects.toBeInstanceOf(UnitNotFoundError);
      await expect(
        restrictGate.execute(
          actor,
          { ...kit.paths.unit, membershipId: 'nope' },
          gate,
        ),
      ).rejects.toBeInstanceOf(MembershipNotFoundError);
    });
  });

  describe('lifting', () => {
    it('removes a restriction and audits it', async () => {
      await restrictGate.execute(actor, kit.paths.member, kit.gate.main.id);

      await new LiftGateRestrictionUseCase(kit.unitOfWork).execute(
        actor,
        kit.paths.member,
        kit.gate.main.id,
      );

      expect(kit.restrictions.gates).toHaveLength(0);
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'gate_restriction.delete',
      });
    });

    it('only lifts restrictions set at that exact level', async () => {
      await restrictService.execute(actor, kit.paths.contract, 'ble_open');

      await expect(
        new LiftServiceRestrictionUseCase(kit.unitOfWork).execute(
          actor,
          kit.paths.member,
          'ble_open',
        ),
      ).rejects.toBeInstanceOf(RestrictionNotFoundError);
      expect(kit.restrictions.services).toHaveLength(1);
    });
  });

  describe('listing and effective access', () => {
    it('lists only the restrictions set at each level', async () => {
      await restrictGate.execute(actor, kit.paths.contract, kit.gate.main.id);
      await restrictService.execute(actor, kit.paths.member, 'remote_open');
      const list = new ListRestrictionsUseCase(
        kit.contracts,
        kit.units,
        kit.memberships,
        kit.restrictions,
      );

      const contractLevel = await list.execute(kit.paths.contract);
      const memberLevel = await list.execute(kit.paths.member);

      expect(contractLevel.gates.map((g) => g.gateName)).toEqual(['Main gate']);
      expect(contractLevel.services).toEqual([]);
      expect(memberLevel.gates).toEqual([]);
      expect(memberLevel.services.map((s) => s.service)).toEqual([
        'remote_open',
      ]);
    });

    it('combines the three levels and reports what blocks each item', async () => {
      await restrictGate.execute(actor, kit.paths.unit, kit.gate.main.id);
      await restrictGate.execute(actor, kit.paths.member, kit.gate.main.id);
      await restrictService.execute(actor, kit.paths.contract, 'remote_open');

      const result = await access.execute(kit.paths.member);

      expect(result.gates).toEqual([
        {
          gateId: kit.gate.main.id,
          name: 'Main gate',
          type: 'vehicle',
          allowed: false,
          restrictedAt: 'unit',
        },
        {
          gateId: kit.gate.pedestrian.id,
          name: 'Pedestrian door',
          type: 'pedestrian',
          allowed: true,
          restrictedAt: null,
        },
      ]);
      expect(result.services).toEqual([
        { service: 'remote_open', allowed: false, restrictedAt: 'contract' },
        { service: 'ble_open', allowed: true, restrictedAt: null },
      ]);
    });

    it('does not apply another unit’s restrictions', async () => {
      const otherUnit = await kit.units.create({
        contractId: kit.contract.id,
        label: 'Apt 9C',
      });
      await restrictGate.execute(
        actor,
        { contractId: kit.contract.id, unitId: otherUnit.id },
        kit.gate.main.id,
      );

      const result = await access.execute(kit.paths.member);

      expect(result.gates.every((g) => g.allowed)).toBe(true);
    });
  });

  describe('as a primary member from the app', () => {
    let asOwner: Actor;

    beforeEach(async () => {
      const ownerUser = await kit.users.create({
        fullName: 'Ana Ruiz',
        phone: '+584147654321',
        email: null,
      });
      const owner = await kit.memberships.create({
        unitId: kit.unit.id,
        userId: ownerUser.id,
        role: 'primary',
        scheduleMode: 'always',
        scheduleRules: [],
        createdByType: 'cms_user',
        createdById: actor.id,
      });
      asOwner = { type: 'member', id: owner.id };
    });

    it('restricts their unit’s members, recorded as theirs', async () => {
      const restriction = await restrictGate.execute(
        asOwner,
        kit.paths.member,
        kit.gate.main.id,
      );

      expect(restriction).toMatchObject({
        createdByType: 'member',
        createdById: asOwner.id,
      });
      expect(kit.audit.entries.at(-1)).toMatchObject({
        actorType: 'member',
        actorId: asOwner.id,
      });
    });

    it('only at member level, and never on primary members', async () => {
      await expect(
        restrictGate.execute(asOwner, kit.paths.unit, kit.gate.main.id),
      ).rejects.toBeInstanceOf(CmsOnlyRestrictionLevelError);
      await expect(
        restrictService.execute(asOwner, kit.paths.contract, 'remote_open'),
      ).rejects.toBeInstanceOf(CmsOnlyRestrictionLevelError);
      await expect(
        restrictGate.execute(
          asOwner,
          { ...kit.paths.unit, membershipId: asOwner.id },
          kit.gate.main.id,
        ),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
    });

    it('can’t lift what the administration set, but can lift their own', async () => {
      await restrictService.execute(actor, kit.paths.member, 'remote_open');
      await restrictService.execute(asOwner, kit.paths.member, 'ble_open');
      const lift = new LiftServiceRestrictionUseCase(kit.unitOfWork);

      await expect(
        lift.execute(asOwner, kit.paths.member, 'remote_open'),
      ).rejects.toBeInstanceOf(SetByAdministrationError);
      await expect(
        lift.execute(asOwner, kit.paths.member, 'ble_open'),
      ).resolves.toBeUndefined();
      expect(kit.restrictions.services.map((r) => r.service)).toEqual([
        'remote_open',
      ]);
    });

    it('stops a primary removed from the unit', async () => {
      await kit.memberships.softDelete(asOwner.id, kit.clock.now());

      await expect(
        restrictGate.execute(asOwner, kit.paths.member, kit.gate.main.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);
    });
  });
});
