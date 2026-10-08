import {
  evaluateAccess,
  RESTRICTION_SCOPES,
  type AccessChannel,
  type AccessRequest,
  type GateSnapshot,
  type MembershipRole,
  type MembershipSnapshot,
  type RestrictionScope,
  type Restrictions,
  type ScheduleMode,
  type Service,
} from './access-policy.js';
import type { ScheduleRule } from './schedule.js';

const TZ = 'America/Bogota';
const CONTRACT = 'contract-1';
const MAIN_GATE: GateSnapshot = { id: 'gate-main', contractId: CONTRACT };
const PEDESTRIAN: GateSnapshot = {
  id: 'gate-pedestrian',
  contractId: CONTRACT,
};
const OTHER_CONTRACT_GATE: GateSnapshot = {
  id: 'gate-x',
  contractId: 'contract-2',
};

// 2026-10-05 is a Monday; Bogotá is UTC-5.
const MONDAY_10AM = new Date('2026-10-05T15:00:00Z');
const MONDAY_8PM = new Date('2026-10-06T01:00:00Z');
const SATURDAY_10AM = new Date('2026-10-10T15:00:00Z');

const WEEKDAYS_8_TO_17: ScheduleRule[] = (
  ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'] as const
).map((dayOfWeek) => ({
  dayOfWeek,
  startMinute: 8 * 60,
  endMinute: 17 * 60,
}));

function member(
  overrides: Partial<MembershipSnapshot> = {},
): MembershipSnapshot {
  return {
    contractId: CONTRACT,
    role: 'primary',
    scheduleMode: 'always',
    scheduleRules: [],
    suspendedAt: null,
    deletedAt: null,
    validFrom: null,
    validUntil: null,
    ...overrides,
  };
}

interface RestrictionInput {
  gateIds?: Partial<Record<RestrictionScope, string[]>>;
  services?: Partial<Record<RestrictionScope, Service[]>>;
}

function restrictions(input: RestrictionInput = {}): Restrictions {
  const scoped = <T>(values: Partial<Record<RestrictionScope, T[]>> = {}) => ({
    contract: new Set(values.contract ?? []),
    unit: new Set(values.unit ?? []),
    membership: new Set(values.membership ?? []),
  });
  return { gateIds: scoped(input.gateIds), services: scoped(input.services) };
}

function request(
  membership: MembershipSnapshot,
  options: {
    at?: Date;
    gate?: GateSnapshot;
    channel?: AccessChannel;
    restrictions?: RestrictionInput;
  } = {},
): AccessRequest {
  return {
    membership,
    gate: options.gate ?? MAIN_GATE,
    channel: 'channel' in options ? options.channel! : 'remote',
    restrictions: restrictions(options.restrictions),
    contractTimeZone: TZ,
    at: options.at ?? MONDAY_10AM,
  };
}

describe('evaluateAccess', () => {
  describe('primary members', () => {
    it('are always allowed', () => {
      for (const at of [MONDAY_10AM, MONDAY_8PM, SATURDAY_10AM]) {
        expect(evaluateAccess(request(member(), { at }))).toEqual({
          granted: true,
        });
      }
    });

    it('ignore schedule rules even if some are stored', () => {
      const primary = member({
        scheduleMode: 'scheduled',
        scheduleRules: WEEKDAYS_8_TO_17,
      });

      expect(evaluateAccess(request(primary, { at: SATURDAY_10AM }))).toEqual({
        granted: true,
      });
    });
  });

  describe.each(['secondary', 'employee'] as const)('%s members', (role) => {
    it('are always allowed with schedule mode "always"', () => {
      const m = member({ role, scheduleMode: 'always' });

      for (const at of [MONDAY_10AM, MONDAY_8PM, SATURDAY_10AM]) {
        expect(evaluateAccess(request(m, { at }))).toEqual({ granted: true });
      }
    });

    it('are allowed inside their schedule', () => {
      const m = member({
        role,
        scheduleMode: 'scheduled',
        scheduleRules: WEEKDAYS_8_TO_17,
      });

      expect(evaluateAccess(request(m, { at: MONDAY_10AM }))).toEqual({
        granted: true,
      });
    });

    it('are denied outside their schedule', () => {
      const m = member({
        role,
        scheduleMode: 'scheduled',
        scheduleRules: WEEKDAYS_8_TO_17,
      });

      for (const at of [MONDAY_8PM, SATURDAY_10AM]) {
        expect(evaluateAccess(request(m, { at }))).toEqual({
          granted: false,
          reason: 'outside_schedule',
        });
      }
    });

    it('are denied when scheduled without any rules', () => {
      const m = member({ role, scheduleMode: 'scheduled', scheduleRules: [] });

      expect(evaluateAccess(request(m))).toEqual({
        granted: false,
        reason: 'outside_schedule',
      });
    });
  });

  it('evaluates schedules in the contract time zone', () => {
    const m = member({
      role: 'employee',
      scheduleMode: 'scheduled',
      scheduleRules: WEEKDAYS_8_TO_17,
    });
    // 13:00 UTC on a Monday: 08:00 in Bogotá (allowed), 22:00 in Tokyo (denied).
    const at = new Date('2026-10-05T13:00:00Z');

    expect(
      evaluateAccess({
        ...request(m, { at }),
        contractTimeZone: 'America/Bogota',
      }).granted,
    ).toBe(true);
    expect(
      evaluateAccess({ ...request(m, { at }), contractTimeZone: 'Asia/Tokyo' })
        .granted,
    ).toBe(false);
  });

  describe('gate restrictions', () => {
    it.each(RESTRICTION_SCOPES)(
      'deny the gate when restricted at %s level, for any role',
      (scope) => {
        for (const role of ['primary', 'secondary', 'employee'] as const) {
          const options = {
            restrictions: { gateIds: { [scope]: [MAIN_GATE.id] } },
          };

          expect(evaluateAccess(request(member({ role }), options))).toEqual({
            granted: false,
            reason: 'gate_restricted',
            scope,
          });
        }
      },
    );

    it('only affect the restricted gate', () => {
      const options = {
        gate: PEDESTRIAN,
        restrictions: { gateIds: { contract: [MAIN_GATE.id] } },
      };

      expect(evaluateAccess(request(member(), options))).toEqual({
        granted: true,
      });
    });

    it('report the widest level when restricted at several levels', () => {
      const options = {
        restrictions: {
          gateIds: { unit: [MAIN_GATE.id], membership: [MAIN_GATE.id] },
        },
      };

      expect(evaluateAccess(request(member(), options))).toEqual({
        granted: false,
        reason: 'gate_restricted',
        scope: 'unit',
      });
    });
  });

  describe('service restrictions', () => {
    it.each(RESTRICTION_SCOPES)(
      'deny remote opening when remote_open is restricted at %s level',
      (scope) => {
        const options = {
          channel: 'remote' as const,
          restrictions: { services: { [scope]: ['remote_open' as const] } },
        };

        expect(evaluateAccess(request(member(), options))).toEqual({
          granted: false,
          reason: 'service_restricted',
          scope,
        });
      },
    );

    it('only affect the matching channel', () => {
      const noRemote = { services: { contract: ['remote_open' as const] } };

      expect(
        evaluateAccess(
          request(member(), { channel: 'remote', restrictions: noRemote }),
        ).granted,
      ).toBe(false);
      expect(
        evaluateAccess(
          request(member(), { channel: 'ble', restrictions: noRemote }),
        ),
      ).toEqual({ granted: true });
    });

    it('deny BLE opening when ble_open is restricted', () => {
      const options = {
        channel: 'ble' as const,
        restrictions: { services: { membership: ['ble_open' as const] } },
      };

      expect(evaluateAccess(request(member(), options))).toEqual({
        granted: false,
        reason: 'service_restricted',
        scope: 'membership',
      });
    });

    it('are reported before gate restrictions', () => {
      const options = {
        restrictions: {
          services: { membership: ['remote_open' as const] },
          gateIds: { contract: [MAIN_GATE.id] },
        },
      };

      expect(evaluateAccess(request(member(), options))).toMatchObject({
        reason: 'service_restricted',
      });
    });
  });

  describe('fails closed on unexpected data', () => {
    it.each([null, undefined, '', 'ALWAYS', 'sometimes'])(
      'denies a secondary member with schedule mode %o',
      (scheduleMode) => {
        const m = member({
          role: 'secondary',
          scheduleMode: scheduleMode as unknown as ScheduleMode,
        });

        expect(evaluateAccess(request(m))).toEqual({
          granted: false,
          reason: 'invalid_schedule_mode',
        });
      },
    );

    it.each([null, undefined, '', 'admin', 'owner'])(
      'denies a member with role %o',
      (role) => {
        const m = member({ role: role as unknown as MembershipRole });

        expect(evaluateAccess(request(m))).toEqual({
          granted: false,
          reason: 'invalid_role',
        });
      },
    );

    it.each([null, undefined, '', 'wifi', 'REMOTE', 'toString', 'constructor'])(
      'denies channel %o',
      (channel) => {
        const options = { channel: channel as unknown as AccessChannel };

        expect(evaluateAccess(request(member(), options))).toEqual({
          granted: false,
          reason: 'invalid_channel',
        });
      },
    );
  });

  describe('membership state', () => {
    it('denies gates from another contract', () => {
      expect(
        evaluateAccess(request(member(), { gate: OTHER_CONTRACT_GATE })),
      ).toEqual({
        granted: false,
        reason: 'gate_not_in_contract',
      });
    });

    it('denies deleted memberships', () => {
      const m = member({ deletedAt: new Date('2026-10-01T00:00:00Z') });

      expect(evaluateAccess(request(m))).toEqual({
        granted: false,
        reason: 'membership_deleted',
      });
    });

    it('denies suspended memberships, even for primary members', () => {
      const m = member({ suspendedAt: new Date('2026-10-01T00:00:00Z') });

      expect(evaluateAccess(request(m))).toEqual({
        granted: false,
        reason: 'membership_suspended',
      });
    });

    it('denies before validFrom and allows from validFrom onwards', () => {
      const m = member({ validFrom: MONDAY_10AM });

      expect(
        evaluateAccess(request(m, { at: new Date(MONDAY_10AM.getTime() - 1) })),
      ).toEqual({
        granted: false,
        reason: 'membership_not_yet_valid',
      });
      expect(evaluateAccess(request(m, { at: MONDAY_10AM }))).toEqual({
        granted: true,
      });
    });

    it('denies from validUntil onwards', () => {
      const m = member({ validUntil: MONDAY_10AM });

      expect(
        evaluateAccess(request(m, { at: new Date(MONDAY_10AM.getTime() - 1) })),
      ).toEqual({ granted: true });
      expect(evaluateAccess(request(m, { at: MONDAY_10AM }))).toEqual({
        granted: false,
        reason: 'membership_expired',
      });
    });

    it('reports the first failing check when several apply', () => {
      const m = member({
        role: 'employee',
        scheduleMode: 'scheduled',
        scheduleRules: WEEKDAYS_8_TO_17,
        suspendedAt: new Date('2026-10-01T00:00:00Z'),
      });
      const options = {
        at: SATURDAY_10AM,
        restrictions: {
          gateIds: { membership: [MAIN_GATE.id] },
          services: { contract: ['remote_open' as const] },
        },
      };

      expect(evaluateAccess(request(m, options))).toEqual({
        granted: false,
        reason: 'membership_suspended',
      });
    });
  });
});
