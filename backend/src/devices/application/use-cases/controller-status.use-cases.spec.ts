import { randomUUID } from 'node:crypto';
import { beforeEach, describe, expect, it } from 'vitest';
import type { Connectivity } from '../../domain/controller-device.js';
import {
  createDevicesTestKit,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import {
  MarkSilentControllersOfflineUseCase,
  ReportControllerStatusUseCase,
} from './controller-status.use-cases.js';

describe('controller status', () => {
  let kit: DevicesTestKit;
  let report: ReportControllerStatusUseCase;
  let sweep: MarkSilentControllersOfflineUseCase;

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    report = new ReportControllerStatusUseCase(kit.statuses, kit.clock);
    sweep = new MarkSilentControllersOfflineUseCase(kit.statuses, kit.clock);
  });

  async function controller(connectivity: Connectivity = 'online') {
    const id = randomUUID();
    await kit.controllers.create({
      id,
      contractId: kit.contract.id,
      name: `Controller ${id}`,
      description: null,
      ipAddress: '192.168.1.10',
      networkId: null,
      bleName: `BLUTY-${id}`,
      connectivity,
      thingName: null,
      secretEncrypted: 'secret',
    });
    return id;
  }

  const stored = (id: string) => kit.controllers.rows.get(id)!;

  describe('a heartbeat', () => {
    it('marks the controller online, with when it was heard and what it reported', async () => {
      const id = await controller();

      await expect(
        report.execute(id, { online: true, firmware: '1.2.0', rssi: -61 }),
      ).resolves.toBe('updated');

      expect(stored(id)).toMatchObject({
        status: 'online',
        lastSeenAt: kit.clock.now(),
        firmwareVersion: '1.2.0',
        rssi: -61,
      });
    });

    it('keeps the firmware version and signal it left out', async () => {
      const id = await controller();
      await report.execute(id, { online: true, firmware: '1.2.0', rssi: -61 });
      kit.clock.advanceBy(60_000);

      await report.execute(id, { online: true });

      expect(stored(id)).toMatchObject({
        lastSeenAt: kit.clock.now(),
        firmwareVersion: '1.2.0',
        rssi: -61,
      });
    });
  });

  it('marks the controller offline on its Last Will', async () => {
    const id = await controller();
    await report.execute(id, { online: true });

    await expect(report.execute(id, { online: false })).resolves.toBe(
      'updated',
    );

    expect(stored(id).status).toBe('offline');
  });

  it('ignores reports from ble_only controllers, unknown ids and ids that are not UUIDs', async () => {
    const bleOnly = await controller('ble_only');

    await expect(report.execute(bleOnly, { online: true })).resolves.toBe(
      'ignored',
    );
    await expect(report.execute(randomUUID(), { online: true })).resolves.toBe(
      'ignored',
    );
    await expect(
      report.execute('e2e-controller', { online: true }),
    ).resolves.toBe('ignored');
    expect(stored(bleOnly).status).toBe('offline');
  });

  it('rejects a payload that is not a status report, changing nothing', async () => {
    const id = await controller();

    await expect(report.execute(id, { online: 'yes' })).resolves.toBe(
      'invalid',
    );

    expect(stored(id)).toMatchObject({ status: 'offline', lastSeenAt: null });
  });

  describe('the sweep', () => {
    it('marks offline the controllers silent for three heartbeats, and only those', async () => {
      const silent = await controller();
      const recent = await controller();
      await report.execute(silent, { online: true });
      kit.clock.advanceBy(60_000);
      await report.execute(recent, { online: true });

      kit.clock.advanceBy(120_001); // silent: just over 3 minutes; recent: 2 minutes
      await expect(sweep.execute()).resolves.toBe(1);

      expect(stored(silent).status).toBe('offline');
      expect(stored(recent).status).toBe('online');
    });

    it('keeps a controller heard exactly three minutes ago online', async () => {
      const id = await controller();
      await report.execute(id, { online: true });
      kit.clock.advanceBy(180_000);

      await expect(sweep.execute()).resolves.toBe(0);
      expect(stored(id).status).toBe('online');
    });
  });
});
