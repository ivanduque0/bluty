import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { UnitNotFoundError } from '../../../units/domain/unit-errors.js';
import {
  AppUserEmailTakenError,
  InvalidPhoneError,
  InvalidScheduleError,
  MemberAlreadyInUnitError,
  MemberLimitExceededError,
  MembershipAlreadySuspendedError,
  MembershipNotFoundError,
  MembershipNotSuspendedError,
} from '../../domain/membership-errors.js';
import type { ScheduleWindow } from '../../domain/schedule-window.js';
import {
  createMembershipsTestKit,
  type MembershipsTestKit,
} from '../testing/in-memory-memberships.js';
import {
  AddMemberUseCase,
  ListMembersUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
  type AddMemberCommand,
} from './member.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };
const WEEKDAYS_9_TO_5: ScheduleWindow[] = [
  { dayOfWeek: 'monday', start: '09:00', end: '17:00' },
  { dayOfWeek: 'friday', start: '22:00', end: '06:00' },
];

describe('member use cases', () => {
  let kit: MembershipsTestKit;
  let add: AddMemberUseCase;
  let n = 0;

  /** A new person each call (unique phone), defaulting to an employee. */
  const person = (
    overrides: Partial<AddMemberCommand> = {},
  ): AddMemberCommand => ({
    fullName: 'María Gómez',
    phone: `0412${String(1_000_000 + n++).slice(-7)}`,
    role: 'employee',
    ...overrides,
  });
  const addTo = (command: AddMemberCommand, unitId = kit.unit.id) =>
    add.execute(actor, kit.contract.id, unitId, command);

  beforeEach(async () => {
    kit = await createMembershipsTestKit();
    add = new AddMemberUseCase(kit.unitOfWork);
  });

  describe('AddMemberUseCase', () => {
    it('creates the user and the membership with access at any time by default', async () => {
      const member = await addTo(
        person({
          fullName: '  María Gómez ',
          phone: '0412-123-4567',
          email: ' Maria@Example.com ',
        }),
      );

      expect(member).toMatchObject({
        unitId: kit.unit.id,
        role: 'employee',
        scheduleMode: 'always',
        scheduleRules: [],
        suspendedAt: null,
        createdByType: 'cms_user',
        createdById: actor.id,
        user: {
          fullName: 'María Gómez',
          phone: '+584121234567',
          email: 'maria@example.com',
        },
      });
      expect(kit.unitLock.locked).toEqual([kit.unit.id]);
      expect(kit.audit.entries).toEqual([
        expect.objectContaining({
          action: 'membership.create',
          entityId: member.id,
        }),
      ]);
    });

    it('stores a schedule when one is sent, splitting windows that cross midnight', async () => {
      const member = await addTo(person({ schedule: WEEKDAYS_9_TO_5 }));

      expect(member.scheduleMode).toBe('scheduled');
      expect(member.scheduleRules).toEqual([
        { dayOfWeek: 'monday', startMinute: 540, endMinute: 1020 },
        { dayOfWeek: 'friday', startMinute: 1320, endMinute: 1440 },
        { dayOfWeek: 'saturday', startMinute: 0, endMinute: 360 },
      ]);
    });

    it('treats an empty schedule as access at any time', async () => {
      const member = await addTo(person({ schedule: [] }));

      expect(member.scheduleMode).toBe('always');
    });

    it('rejects a schedule for a primary member and invalid windows', async () => {
      await expect(
        addTo(person({ role: 'primary', schedule: WEEKDAYS_9_TO_5 })),
      ).rejects.toBeInstanceOf(InvalidScheduleError);
      await expect(
        addTo(
          person({
            schedule: [{ dayOfWeek: 'monday', start: '08:00', end: '08:00' }],
          }),
        ),
      ).rejects.toBeInstanceOf(InvalidScheduleError);
    });

    it('rejects invalid phones', async () => {
      await expect(addTo(person({ phone: '12345' }))).rejects.toBeInstanceOf(
        InvalidPhoneError,
      );
      expect(kit.users.rows.size).toBe(0);
    });

    it('reuses the existing app user for the same phone, as is', async () => {
      const first = await addTo(
        person({ fullName: 'Ana', phone: '04121111111' }),
      );
      const otherUnit = await kit.units.create({
        contractId: kit.contract.id,
        label: 'Apt 7A',
      });

      const second = await addTo(
        person({ fullName: 'Another name', phone: '+58 412 1111111' }),
        otherUnit.id,
      );

      expect(second.userId).toBe(first.userId);
      expect(second.user.fullName).toBe('Ana');
      expect(kit.users.rows.size).toBe(1);
    });

    it('rejects a person already in the unit', async () => {
      await addTo(person({ phone: '04121111111' }));

      await expect(
        addTo(person({ phone: '04121111111' })),
      ).rejects.toBeInstanceOf(MemberAlreadyInUnitError);
    });

    it('rejects an email that belongs to another app user', async () => {
      await addTo(person({ email: 'taken@example.com' }));

      await expect(
        addTo(person({ email: 'TAKEN@example.com' })),
      ).rejects.toBeInstanceOf(AppUserEmailTakenError);
    });

    it('rejects units that are deleted or belong to a deleted contract', async () => {
      await kit.units.softDelete(kit.unit.id, kit.clock.now());
      await expect(addTo(person())).rejects.toBeInstanceOf(UnitNotFoundError);

      await kit.contracts.softDelete(kit.contract.id, kit.clock.now());
      await expect(addTo(person())).rejects.toBeInstanceOf(
        ContractNotFoundError,
      );
    });
  });

  describe('member limits', () => {
    it('enforces the limit of each role, with a clear message', async () => {
      await addTo(person({ role: 'employee' }));
      await addTo(person({ role: 'employee' }));

      await expect(addTo(person({ role: 'employee' }))).rejects.toThrow(
        new MemberLimitExceededError('Apt 4B', 'employee', 2, 2),
      );
      await expect(addTo(person({ role: 'secondary' }))).resolves.toBeDefined();
    });

    it('counts suspended members, but not removed ones', async () => {
      const suspended = await addTo(person());
      const removed = await addTo(person());
      await new SuspendMemberUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        kit.contract.id,
        kit.unit.id,
        suspended.id,
      );

      await expect(addTo(person())).rejects.toBeInstanceOf(
        MemberLimitExceededError,
      );

      await new RemoveMemberUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        kit.contract.id,
        kit.unit.id,
        removed.id,
      );
      await expect(addTo(person())).resolves.toBeDefined();
    });

    it('uses the limit configured at that moment, and a limit of 0 blocks the role', async () => {
      kit = await createMembershipsTestKit({ maxSecondaryPerUnit: 0 });
      add = new AddMemberUseCase(kit.unitOfWork);

      await expect(addTo(person({ role: 'secondary' }))).rejects.toThrow(
        /0 of 0 secondary members/,
      );
    });

    it('rolls back the new app user when the limit is exceeded', async () => {
      await addTo(person());
      await addTo(person());
      const usersBefore = kit.users.rows.size;

      await expect(addTo(person())).rejects.toBeInstanceOf(
        MemberLimitExceededError,
      );
      expect(kit.users.rows.size).toBe(usersBefore);
      expect(kit.audit.entries).toHaveLength(2);
    });
  });

  describe('UpdateMemberUseCase', () => {
    const update = (membershipId: string, command: object) =>
      new UpdateMemberUseCase(kit.unitOfWork).execute(
        actor,
        kit.contract.id,
        kit.unit.id,
        membershipId,
        command,
      );

    it('sets, keeps and clears the schedule', async () => {
      const member = await addTo(person());

      const scheduled = await update(member.id, { schedule: WEEKDAYS_9_TO_5 });
      expect(scheduled.scheduleMode).toBe('scheduled');

      const sameSchedule = await update(member.id, { role: 'secondary' });
      expect(sameSchedule).toMatchObject({
        role: 'secondary',
        scheduleMode: 'scheduled',
        scheduleRules: scheduled.scheduleRules,
      });

      const cleared = await update(member.id, { schedule: null });
      expect(cleared).toMatchObject({
        scheduleMode: 'always',
        scheduleRules: [],
      });
    });

    it('removes the schedule when promoting to primary', async () => {
      const member = await addTo(person({ schedule: WEEKDAYS_9_TO_5 }));

      const promoted = await update(member.id, { role: 'primary' });

      expect(promoted).toMatchObject({
        role: 'primary',
        scheduleMode: 'always',
        scheduleRules: [],
      });
    });

    it('checks the limit of the new role, not the current one', async () => {
      await addTo(person({ role: 'primary' }));
      await addTo(person({ role: 'primary' }));
      const employee = await addTo(person());

      await expect(
        update(employee.id, { role: 'primary' }),
      ).rejects.toBeInstanceOf(MemberLimitExceededError);
      // Changing only the schedule doesn't touch limits.
      await expect(
        update(employee.id, { schedule: WEEKDAYS_9_TO_5 }),
      ).resolves.toBeDefined();
    });

    it('audits before and after', async () => {
      const member = await addTo(person());

      await update(member.id, { role: 'secondary' });

      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'membership.update',
        before: expect.objectContaining({ role: 'employee' }),
        after: expect.objectContaining({ role: 'secondary' }),
      });
    });
  });

  describe('suspend, reactivate and remove', () => {
    const ids = () => [kit.contract.id, kit.unit.id] as const;

    it('suspends and reactivates, recording who did it', async () => {
      const member = await addTo(person());
      const suspend = new SuspendMemberUseCase(kit.unitOfWork, kit.clock);
      const reactivate = new ReactivateMemberUseCase(kit.unitOfWork);

      const suspended = await suspend.execute(actor, ...ids(), member.id);
      expect(suspended).toMatchObject({
        suspendedAt: kit.clock.now(),
        suspendedByType: 'cms_user',
        suspendedById: actor.id,
      });
      await expect(
        suspend.execute(actor, ...ids(), member.id),
      ).rejects.toBeInstanceOf(MembershipAlreadySuspendedError);

      const reactivated = await reactivate.execute(actor, ...ids(), member.id);
      expect(reactivated.suspendedAt).toBeNull();
      await expect(
        reactivate.execute(actor, ...ids(), member.id),
      ).rejects.toBeInstanceOf(MembershipNotSuspendedError);
    });

    it('removes a member, freeing the slot and allowing them to be added again', async () => {
      const member = await addTo(person({ phone: '04121111111' }));

      await new RemoveMemberUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        ...ids(),
        member.id,
      );

      expect(kit.memberships.rows.get(member.id)?.deletedAt).toEqual(
        kit.clock.now(),
      );
      await expect(
        addTo(person({ phone: '04121111111' })),
      ).resolves.toBeDefined();
    });

    it('fails for members of another unit', async () => {
      const member = await addTo(person());
      const otherUnit = await kit.units.create({
        contractId: kit.contract.id,
        label: 'Apt 9C',
      });

      await expect(
        new SuspendMemberUseCase(kit.unitOfWork, kit.clock).execute(
          actor,
          kit.contract.id,
          otherUnit.id,
          member.id,
        ),
      ).rejects.toBeInstanceOf(MembershipNotFoundError);
    });
  });

  describe('ListMembersUseCase', () => {
    it('lists active and suspended members by name, without removed ones', async () => {
      await addTo(person({ fullName: 'Zoe' }));
      const ana = await addTo(person({ fullName: 'Ana' }));
      const removed = await addTo(
        person({ fullName: 'Bob', role: 'secondary' }),
      );
      await new SuspendMemberUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        kit.contract.id,
        kit.unit.id,
        ana.id,
      );
      await new RemoveMemberUseCase(kit.unitOfWork, kit.clock).execute(
        actor,
        kit.contract.id,
        kit.unit.id,
        removed.id,
      );

      const members = await new ListMembersUseCase(
        kit.contracts,
        kit.units,
        kit.memberships,
      ).execute(kit.contract.id, kit.unit.id);

      expect(members.map((m) => m.user.fullName)).toEqual(['Ana', 'Zoe']);
    });
  });
});
