import { Logger } from '@nestjs/common';
import type {
  MqttConnection,
  MqttMessageHandler,
} from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import { ALL_ACCESS_EVENTS } from '../../shared/infrastructure/mqtt/topics.js';
import type {
  ApplyRemoteReportUseCase,
  RemoteReportOutcome,
} from '../application/use-cases/apply-remote-report.use-case.js';
import { RemoteReportsListener } from './remote-reports.listener.js';

const CONTROLLER = '0c000000-0000-4000-8000-000000000001';
const TOPIC = `bluty/${CONTROLLER}/events/access`;

describe('RemoteReportsListener', () => {
  let handler: MqttMessageHandler;
  let outcome: RemoteReportOutcome;
  const execute = vi.fn(() => Promise.resolve(outcome));
  const warn = vi.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});

  beforeEach(async () => {
    execute.mockClear();
    warn.mockClear();
    outcome = { status: 'applied' };
    const mqtt = {
      subscribe: (filter: string, h: MqttMessageHandler) => {
        expect(filter).toBe(ALL_ACCESS_EVENTS);
        handler = h;
        return Promise.resolve();
      },
    } as unknown as MqttConnection;
    await new RemoteReportsListener(mqtt, {
      execute,
    } as unknown as ApplyRemoteReportUseCase).onModuleInit();
  });

  it('applies remote opening reports', async () => {
    const payload = { eventId: 'e1', channel: 'remote', result: 'granted' };

    await handler(TOPIC, payload);

    expect(execute).toHaveBeenCalledWith(CONTROLLER, payload);
    expect(warn).not.toHaveBeenCalled();
  });

  it('logs a remote report it ignores', async () => {
    outcome = { status: 'ignored', reason: 'gate_not_driven' };

    await handler(TOPIC, { channel: 'remote' });

    expect(warn).toHaveBeenCalledWith(
      `Remote report on ${TOPIC} ignored: gate_not_driven`,
    );
  });

  it('silently leaves BLE reports to access events', async () => {
    await handler(TOPIC, { eventId: 'e1', result: 'granted' });

    expect(execute).not.toHaveBeenCalled();
    expect(warn).not.toHaveBeenCalled();
  });
});
