export interface Heartbeat {
  seenAt: Date;
  /** Only what the controller reported: a field it left out keeps its stored value. */
  firmwareVersion: string | null;
  rssi: number | null;
}

/**
 * The connection state of online controllers, written from their MQTT status messages. Each
 * write is one statement that only touches existing online controllers, so a message for an
 * unknown, ble_only or just deleted controller changes nothing.
 */
export abstract class ControllerStatusRepository {
  /** False when there's no online controller with that id. */
  abstract markOnline(id: string, heartbeat: Heartbeat): Promise<boolean>;
  /** False when there's no online controller with that id. */
  abstract markOffline(id: string): Promise<boolean>;
  /** Marks offline every controller still online and last seen before the cutoff; how many. */
  abstract markSilentOffline(cutoff: Date): Promise<number>;
}
