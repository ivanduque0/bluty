import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { mqttOptionsFromEnv } from './mqtt-options.js';

describe('mqttOptionsFromEnv', () => {
  const dir = mkdtempSync(join(tmpdir(), 'bluty-mqtt-'));
  for (const name of ['ca.crt', 'api.crt', 'api.key']) {
    writeFileSync(join(dir, name), `${name} contents`);
  }
  const env = {
    MQTT_URL: 'mqtts://localhost:8883',
    MQTT_CA_FILE: join(dir, 'ca.crt'),
    MQTT_CERT_FILE: join(dir, 'api.crt'),
    MQTT_KEY_FILE: join(dir, 'api.key'),
    MQTT_CLIENT_ID: 'bluty-backend',
  };

  it('is null without MQTT_URL', () => {
    expect(mqttOptionsFromEnv({ MQTT_CLIENT_ID: 'bluty-backend' })).toBeNull();
  });

  it('reads the certificate files and keeps the session for a day', () => {
    expect(mqttOptionsFromEnv(env)).toEqual({
      url: 'mqtts://localhost:8883',
      ca: 'ca.crt contents',
      cert: 'api.crt contents',
      key: 'api.key contents',
      clientId: 'bluty-backend',
      sessionExpirySeconds: 86_400,
    });
  });

  it('fails at startup when a certificate file is missing', () => {
    expect(() =>
      mqttOptionsFromEnv({ ...env, MQTT_KEY_FILE: join(dir, 'missing.key') }),
    ).toThrow(/MQTT_KEY_FILE.*missing\.key/);
  });
});
