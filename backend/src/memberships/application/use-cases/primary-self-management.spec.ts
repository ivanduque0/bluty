import type { Actor } from '../../../shared/application/actor.js';
import {
  FullNameRequiredError,
  MemberNotManageableError,
  NotPrimaryOfUnitError,
  SetByAdministrationError,
} from '../../domain/membership-errors.js';
import type { MembershipWithUser } from '../../domain/membership.js';
import {
  createMembershipsTestKit,
  type MembershipsTestKit,
} from '../testing/in-memory-memberships.js';
import {
  AddMemberUseCase,
  LookupMemberPhoneUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
  type AddMemberCommand,
} from './member.use-cases.js';
import { ResolveActingPrimaryUseCase } from './resolve-acting-primary.use-case.js';

const admin: Actor = { type: 'cms_user', id: 'staff-1' };

/** docs/architecture.md, section 4.4: what a primary member can do from the app. */
describe('self-management by primary members', () => {
  let kit: MembershipsTestKit;
  let add: AddMemberUseCase;
  let owner: MembershipWithUser;
  let asOwner: Actor;
  let n = 0;

  const person = (
    overrides: Partial<AddMemberCommand> = {},
  ): AddMemberCommand => ({
    fullName: 'Pedro Pérez',
    phone: `0414${String(1_000_000 + n++).slice(-7)}`,
    role: 'employee',
    ...overrides,
  });
  const resolver = () =>
    new ResolveActingPrimaryUseCase(kit.memberships, kit.contracts, kit.units);
  const addAs = (actor: Actor, command: AddMemberCommand) =>
    add.execute(actor, kit.contract.id, kit.unit.id, command);

  beforeEach(async () => {
    kit = await createMembershipsTestKit();
    add = new AddMemberUseCase(kit.unitOfWork);
    owner = await addAs(
      admin,
      person({ fullName: 'Ana Ruiz', role: 'primary' }),
    );
    asOwner = await resolver().execute(
      owner.userId,
      kit.contract.id,
      kit.unit.id,
    );
  });

  it('acts through their primary membership, which is recorded as the author', async () => {
    expect(asOwner).toEqual({ type: 'member', id: owner.id });

    const employee = await addAs(asOwner, person());

    expect(employee).toMatchObject({
      createdByType: 'member',
      createdById: owner.id,
    });
    expect(kit.audit.entries.at(-1)).toMatchObject({
      actorType: 'member',
      actorId: owner.id,
      action: 'membership.create',
    });
  });

  describe('who can act', () => {
    it('rejects secondary members, suspended primaries and other units', async () => {
      const secondary = await addAs(admin, person({ role: 'secondary' }));
      const resolve = resolver();

      await expect(
        resolve.execute(secondary.userId, kit.contract.id, kit.unit.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);
      await expect(
        resolve.execute(owner.userId, kit.contract.id, 'another-unit'),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);

      await new SuspendMemberUseCase(kit.unitOfWork, kit.clock).execute(
        admin,
        kit.contract.id,
        kit.unit.id,
        owner.id,
      );
      await expect(
        resolve.execute(owner.userId, kit.contract.id, kit.unit.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);
    });

    it('rejects a unit of another contract, a deleted unit and a deleted contract', async () => {
      const resolve = resolver();

      await expect(
        resolve.execute(owner.userId, 'another-contract', kit.unit.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);

      await kit.units.softDelete(kit.unit.id, kit.clock.now());
      await expect(
        resolve.execute(owner.userId, kit.contract.id, kit.unit.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);
    });

    it('rejects the primaries of a deleted contract', async () => {
      await kit.contracts.softDelete(kit.contract.id, kit.clock.now());

      await expect(
        resolver().execute(owner.userId, kit.contract.id, kit.unit.id),
      ).rejects.toBeInstanceOf(NotPrimaryOfUnitError);
    });

    it('re-checks inside the transaction, so a primary suspended meanwhile is stopped', async () => {
      await kit.memberships.suspend(owner.id, kit.clock.now(), admin);

      await expect(addAs(asOwner, person())).rejects.toBeInstanceOf(
        NotPrimaryOfUnitError,
      );
    });
  });

  describe('primary members are CMS-only', () => {
    it("can't add, promote, change, suspend or remove primaries", async () => {
      const coOwner = await addAs(admin, person({ role: 'primary' }));
      const employee = await addAs(asOwner, person());
      const path = [kit.contract.id, kit.unit.id] as const;

      await expect(
        addAs(asOwner, person({ role: 'primary' })),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
      await expect(
        new UpdateMemberUseCase(kit.unitOfWork).execute(
          asOwner,
          ...path,
          employee.id,
          { role: 'primary' },
        ),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
      await expect(
        new UpdateMemberUseCase(kit.unitOfWork).execute(
          asOwner,
          ...path,
          coOwner.id,
          { role: 'secondary' },
        ),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
      await expect(
        new SuspendMemberUseCase(kit.unitOfWork, kit.clock).execute(
          asOwner,
          ...path,
          coOwner.id,
        ),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
      await expect(
        new RemoveMemberUseCase(kit.unitOfWork, kit.clock).execute(
          asOwner,
          ...path,
          owner.id,
        ),
      ).rejects.toBeInstanceOf(MemberNotManageableError);
    });
  });

  describe('suspensions', () => {
    it('lets the primary undo their own suspensions, not the administration’s', async () => {
      const path = [kit.contract.id, kit.unit.id] as const;
      const suspend = new SuspendMemberUseCase(kit.unitOfWork, kit.clock);
      const reactivate = new ReactivateMemberUseCase(kit.unitOfWork);
      const byOwner = await addAs(asOwner, person());
      const byAdmin = await addAs(asOwner, person());

      await suspend.execute(asOwner, ...path, byOwner.id);
      await suspend.execute(admin, ...path, byAdmin.id);

      await expect(
        reactivate.execute(asOwner, ...path, byOwner.id),
      ).resolves.toMatchObject({ suspendedAt: null });
      await expect(
        reactivate.execute(asOwner, ...path, byAdmin.id),
      ).rejects.toBeInstanceOf(SetByAdministrationError);
      await expect(
        reactivate.execute(admin, ...path, byAdmin.id),
      ).resolves.toMatchObject({ suspendedAt: null });
    });
  });

  describe('adding by phone', () => {
    it('needs a name for a new phone, and reuses existing users with their own name', async () => {
      await expect(
        addAs(asOwner, person({ fullName: null })),
      ).rejects.toBeInstanceOf(FullNameRequiredError);

      const other = await kit.units.create({
        contractId: kit.contract.id,
        label: 'Apt 7A',
      });
      const existing = await add.execute(
        admin,
        kit.contract.id,
        other.id,
        person({ fullName: 'Luisa Mora', phone: '04149990000' }),
      );

      const added = await addAs(
        asOwner,
        person({ fullName: null, phone: '0414-999-0000' }),
      );
      expect(added.userId).toBe(existing.userId);
      expect(added.user.fullName).toBe('Luisa Mora');
    });

    it('looks up a phone: normalised number, existing user and whether they are already in the unit', async () => {
      const lookup = new LookupMemberPhoneUseCase(
        kit.contracts,
        kit.units,
        kit.users,
        kit.memberships,
      );
      const employee = await addAs(asOwner, person({ fullName: 'Luisa Mora' }));

      await expect(
        lookup.execute(asOwner, kit.contract.id, kit.unit.id, '0412-000-0000'),
      ).resolves.toEqual({
        phone: '+584120000000',
        user: null,
        alreadyInUnit: false,
      });
      await expect(
        lookup.execute(
          asOwner,
          kit.contract.id,
          kit.unit.id,
          employee.user.phone,
        ),
      ).resolves.toMatchObject({
        user: { fullName: 'Luisa Mora' },
        alreadyInUnit: true,
      });
    });
  });
});
