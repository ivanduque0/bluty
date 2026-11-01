import { describe, expect, it } from 'vitest';
import { MqttConnection, MqttUnavailableError } from './mqtt-connection.js';

describe('MqttConnection without a broker configured', () => {
  const connection = new MqttConnection(null);
  connection.onApplicationBootstrap();

  it('is disabled and never connected', () => {
    expect(connection.enabled).toBe(false);
    expect(connection.connected).toBe(false);
  });

  it('refuses to publish', async () => {
    await expect(connection.publish('bluty/c1/cmd/open', {})).rejects.toThrow(
      MqttUnavailableError,
    );
  });

  it('accepts subscriptions, which never receive anything', async () => {
    await expect(
      connection.subscribe('bluty/+/status', () => undefined),
    ).resolves.toBeUndefined();
  });

  it('closes without error', async () => {
    await expect(connection.onModuleDestroy()).resolves.toBeUndefined();
  });
});
