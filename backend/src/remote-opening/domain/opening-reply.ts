/**
 * What the controller answered to a remote opening command: the gate opened, or it couldn't
 * open it (the reason is the controller's, e.g. `actuator_unreachable`).
 */
export type OpeningReply =
  { result: 'granted' } | { result: 'failed'; reason: string };

/** The reply, or null when the value isn't one: it crosses process boundaries, check it. */
export function parseOpeningReply(value: unknown): OpeningReply | null {
  if (typeof value !== 'object' || value === null) return null;
  const { result, reason } = value as Record<string, unknown>;
  if (result === 'granted') return { result };
  if (result === 'failed' && typeof reason === 'string' && reason !== '') {
    return { result, reason };
  }
  return null;
}
