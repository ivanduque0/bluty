import type { MembershipSnapshot } from '../../../access/domain/access-policy.js';
import { InMemoryAccessEventRepository } from '../../../access-events/application/testing/in-memory-access-events.js';
import { InMemoryUserDeviceRepository } from '../../../app-auth/application/testing/in-memory-app-auth.js';
import { StubRestrictionRepository } from '../../../app-sync/application/testing/in-memory-sync.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import type { OpenCommand } from '../../domain/remote-opening.js';
import { InMemoryPendingOpenings } from '../../infrastructure/in-memory-pending-openings.js';
import {
  OpeningCommands,
  OpeningCommandsUnavailableError,
} from '../ports/opening-commands.js';
import {
  RemoteOpeningReadModel,
  type OpeningGate,
  type OpeningMembership,
} from '../ports/remote-opening-read-model.js';
import { ApplyRemoteReportUseCase } from '../use-cases/apply-remote-report.use-case.js';
import { OpenGateUseCase } from '../use-cases/open-gate.use-case.js';

/** In-memory adapters for unit-testing remote opening without a database or a broker. */

interface TestController {
  id: string;
  gateIds: string[];
  lastSeenAt: Date | null;
  status?: 'online' | 'offline';
  connectivity?: 'online' | 'ble_only';
}

export class InMemoryRemoteOpeningReadModel extends RemoteOpeningReadModel {
  readonly memberships = new Map<
    string,
    OpeningMembership & { userId: string }
  >();
  readonly gates = new Map<string, OpeningGate>();
  readonly controllers: TestController[] = [];

  /** A primary member of "Apt 4B" in the "torres" contract, unless overridden. */
  addMembership(
    id: string,
    userId: string,
    overrides: Partial<MembershipSnapshot> & { suspended?: boolean } = {},
  ): void {
    const { suspended, ...snapshot } = overrides;
    this.memberships.set(id, {
      id,
      userId,
      unitId: 'unit-4b',
      snapshot: {
        contractId: 'torres',
        role: 'primary',
        scheduleMode: 'always',
        scheduleRules: [],
        suspendedAt: suspended ? new Date('2026-10-01T00:00:00Z') : null,
        deletedAt: null,
        validFrom: null,
        validUntil: null,
        ...snapshot,
      },
      contractTimeZone: 'America/Caracas',
      names: {
        userFullName: 'María Gómez',
        userPhone: '+584121234567',
        unitLabel: 'Apt 4B',
        contractName: 'Torres del Parque',
      },
    });
  }

  findMembershipOfUser(
    userId: string,
    membershipId: string,
  ): Promise<OpeningMembership | null> {
    const membership = this.memberships.get(membershipId);
    if (membership?.userId !== userId) return Promise.resolve(null);
    const { userId: _userId, ...opening } = membership;
    return Promise.resolve(opening);
  }

  findGate(gateId: string): Promise<OpeningGate | null> {
    return Promise.resolve(this.gates.get(gateId) ?? null);
  }

  /** Same choice as the SQL query: online and connected, heard from last. */
  findReachableController(gateId: string): Promise<string | null> {
    const [best] = this.controllers
      .filter(
        (c) =>
          c.gateIds.includes(gateId) &&
          (c.status ?? 'online') === 'online' &&
          (c.connectivity ?? 'online') === 'online',
      )
      .sort(
        (a, b) =>
          (b.lastSeenAt?.getTime() ?? -Infinity) -
          (a.lastSeenAt?.getTime() ?? -Infinity),
      );
    return Promise.resolve(best?.id ?? null);
  }
}

/** Records every command; `onSend` plays the controller, synchronously while sending. */
export class RecordingOpeningCommands extends OpeningCommands {
  readonly sent: { controllerId: string; command: OpenCommand }[] = [];
  available = true;
  /** The broker never acknowledges the command (it's down). */
  hang = false;
  /** The link goes away between the check and the send. */
  failWithUnavailable = false;
  onSend: ((command: OpenCommand) => void) | null = null;

  send(controllerId: string, command: OpenCommand): Promise<void> {
    if (!this.available || this.failWithUnavailable) {
      return Promise.reject(new OpeningCommandsUnavailableError());
    }
    this.sent.push({ controllerId, command });
    this.onSend?.(command);
    return this.hang ? new Promise(() => {}) : Promise.resolve();
  }
}

export function createRemoteOpeningTestKit({
  timeoutMs = 60,
}: { timeoutMs?: number } = {}) {
  // A Monday afternoon in Caracas.
  const clock = new FixedClock(new Date('2026-11-02T15:00:00Z'));
  const events = new InMemoryAccessEventRepository(clock);
  const devices = new InMemoryUserDeviceRepository(clock);
  const readModel = new InMemoryRemoteOpeningReadModel();
  const restrictions = new StubRestrictionRepository();
  const pending = new InMemoryPendingOpenings();
  const commands = new RecordingOpeningCommands();
  const open = new OpenGateUseCase(
    devices,
    readModel,
    events,
    restrictions,
    pending,
    commands,
    clock,
    timeoutMs,
  );
  const applyReport = new ApplyRemoteReportUseCase(events, pending);
  return {
    clock,
    events,
    devices,
    readModel,
    restrictions,
    pending,
    commands,
    open,
    applyReport,
    timeoutMs,
  };
}
