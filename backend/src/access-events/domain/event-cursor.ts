/**
 * Keyset pagination over (occurred_at DESC, id DESC): stable while new events arrive,
 * unlike offsets. The cursor is opaque to clients.
 */
export interface EventCursor {
  occurredAt: Date;
  id: string;
}

export function encodeCursor(cursor: EventCursor): string {
  return Buffer.from(
    `${cursor.occurredAt.toISOString()}|${cursor.id}`,
  ).toString('base64url');
}

/** Returns null for anything that isn't a cursor produced by encodeCursor. */
export function decodeCursor(value: string): EventCursor | null {
  const [iso, id, ...rest] = Buffer.from(value, 'base64url')
    .toString('utf8')
    .split('|');
  const occurredAt = new Date(iso ?? '');
  const uuid = /^[0-9a-f-]{36}$/i;
  if (
    rest.length > 0 ||
    Number.isNaN(occurredAt.getTime()) ||
    !uuid.test(id ?? '')
  ) {
    return null;
  }
  return { occurredAt, id: id! };
}
