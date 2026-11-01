/**
 * What an online controller publishes on `bluty/{id}/status` (docs/architecture.md §6): a
 * heartbeat every 60 s, `{"online": true, "firmware": "1.2.0", "rssi": -61}`, and as its MQTT
 * Last Will, which the broker publishes if it drops without saying goodbye, `{"online": false}`.
 */
export type StatusReport =
  | { online: true; firmwareVersion: string | null; rssi: number | null }
  | { online: false };

export const HEARTBEAT_INTERVAL_MS = 60_000;
/** A controller is offline once it has missed three heartbeats. */
export const SILENCE_LIMIT_MS = 3 * HEARTBEAT_INTERVAL_MS;

const MAX_FIRMWARE_VERSION_LENGTH = 32;
/** Wi-Fi signal in dBm, as the ESP32 reports it. */
const MIN_RSSI = -127;

/** The report, or null when the payload isn't one: it comes from a device, never trust it. */
export function parseStatusReport(payload: unknown): StatusReport | null {
  if (typeof payload !== 'object' || payload === null) return null;
  const { online, firmware, rssi } = payload as Record<string, unknown>;
  if (online === false) return { online: false };
  if (online !== true) return null;

  if (firmware !== undefined && !isFirmwareVersion(firmware)) return null;
  if (rssi !== undefined && !isRssi(rssi)) return null;
  return {
    online: true,
    firmwareVersion: firmware ?? null,
    rssi: rssi ?? null,
  };
}

/** Online controllers last heard from before this are considered gone. */
export function silenceCutoff(now: Date): Date {
  return new Date(now.getTime() - SILENCE_LIMIT_MS);
}

function isFirmwareVersion(value: unknown): value is string {
  return (
    typeof value === 'string' &&
    value.length > 0 &&
    value.length <= MAX_FIRMWARE_VERSION_LENGTH &&
    // Printable ASCII only: it's shown in the CMS.
    /^[\x20-\x7e]+$/.test(value)
  );
}

function isRssi(value: unknown): value is number {
  return (
    typeof value === 'number' &&
    Number.isInteger(value) &&
    value >= MIN_RSSI &&
    value <= 0
  );
}
