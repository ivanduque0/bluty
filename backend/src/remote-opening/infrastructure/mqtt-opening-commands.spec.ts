import { describe, expect, it } from 'vitest';
import type { MqttConnection } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import { MqttOpeningCommands } from './mqtt-opening-commands.js';

const commandsWith = (link: Pick<MqttConnection, 'enabled' | 'connected'>) =>
  new MqttOpeningCommands(link as MqttConnection);

describe('MqttOpeningCommands', () => {
  it('is available while connected to the broker', () => {
    expect(commandsWith({ enabled: true, connected: true }).available).toBe(
      true,
    );
  });

  it('is not available while the broker is unreachable, so nobody waits 15 s for nothing', () => {
    expect(commandsWith({ enabled: true, connected: false }).available).toBe(
      false,
    );
  });

  it('is not available without MQTT configured', () => {
    expect(commandsWith({ enabled: false, connected: false }).available).toBe(
      false,
    );
  });
});
