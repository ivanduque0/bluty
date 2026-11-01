import { Logger } from '@nestjs/common';
import type { MqttConnection } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import type { MqttMessageHandler } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import { ALL_ACCESS_EVENTS } from '../../shared/infrastructure/mqtt/topics.js';
import type {
  ControllerEventOutcome,
  ReportControllerEventUseCase,
} from '../application/use-cases/report-controller-event.use-case.js';
import { ControllerEventsListener } from './controller-events.listener.js';

const TOPIC = 'bluty/0c000000-0000-4000-8000-000000000001/events/access';

describe('ControllerEventsListener', () => {
  let handler: MqttMessageHandler;
  let outcome: ControllerEventOutcome;
  const execute = vi.fn(() => Promise.resolve(outcome));
  const warn = vi.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});

  beforeEach(async () => {
    execute.mockClear();
    warn.mockClear();
    outcome = { status: 'stored' };
    const mqtt = {
      subscribe: (filter: string, h: MqttMessageHandler) => {
        expect(filter).toBe(ALL_ACCESS_EVENTS);
        handler = h;
        return Promise.resolve();
      },
    } as unknown as MqttConnection;
    await new ControllerEventsListener(mqtt, {
      execute,
    } as unknown as ReportControllerEventUseCase).onModuleInit();
  });

  it('hands BLE reports to the use case, as before', async () => {
    const payload = { eventId: 'e1', result: 'granted' };

    await handler(TOPIC, payload);

    expect(execute).toHaveBeenCalledWith(
      '0c000000-0000-4000-8000-000000000001',
      payload,
    );
    expect(warn).not.toHaveBeenCalled();
  });

  it('still logs a BLE report it ignores', async () => {
    outcome = { status: 'ignored', reason: 'invalid_payload' };

    await handler(TOPIC, { result: 'denied' });

    expect(warn).toHaveBeenCalledWith(
      `Event on ${TOPIC} ignored: invalid_payload`,
    );
  });

  it('silently leaves remote opening reports to remote opening', async () => {
    await handler(TOPIC, { eventId: 'e1', channel: 'remote' });

    expect(execute).not.toHaveBeenCalled();
    expect(warn).not.toHaveBeenCalled();
  });
});
