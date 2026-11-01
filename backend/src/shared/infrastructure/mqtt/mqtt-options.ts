import { readFileSync } from 'node:fs';
import type { EnvironmentVariables } from '../../config/env.validation.js';
import type { MqttOptions } from './mqtt-connection.js';

type MqttEnvironment = Pick<
  EnvironmentVariables,
  | 'MQTT_URL'
  | 'MQTT_CA_FILE'
  | 'MQTT_CERT_FILE'
  | 'MQTT_KEY_FILE'
  | 'MQTT_CLIENT_ID'
>;

/** Events a controller sends while the API is down wait this long at the broker. */
const SESSION_EXPIRY_SECONDS = 24 * 60 * 60;

/** The connection's options, or null when MQTT_URL is unset. Fails if a file can't be read. */
export function mqttOptionsFromEnv(env: MqttEnvironment): MqttOptions | null {
  if (!env.MQTT_URL) return null;
  return {
    url: env.MQTT_URL,
    ca: readPem('MQTT_CA_FILE', env.MQTT_CA_FILE),
    cert: readPem('MQTT_CERT_FILE', env.MQTT_CERT_FILE),
    key: readPem('MQTT_KEY_FILE', env.MQTT_KEY_FILE),
    clientId: env.MQTT_CLIENT_ID,
    sessionExpirySeconds: SESSION_EXPIRY_SECONDS,
  };
}

function readPem(name: string, path: string | undefined): string {
  try {
    return readFileSync(path ?? '', 'utf8');
  } catch (error) {
    const reason = error instanceof Error ? error.message : String(error);
    throw new Error(`${name}: can't read ${path}: ${reason}`);
  }
}
