/**
 * A controller allowed to drive an actuator. Each pair has its own key for the HMAC
 * challenge–response between them, so one controller can be revoked without re-keying the
 * others. The key is not part of this model.
 */
export interface DeviceLink {
  controllerId: string;
  actuatorId: string;
  createdAt: Date;
}
