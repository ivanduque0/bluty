/**
 * Keyset pagination over (person's normalized name, membership id), the order the CMS
 * lists app users' memberships in: stable while people are added, unlike offsets. The
 * cursor is opaque to clients.
 */
export interface AppUserCursor {
  name: string;
  /** Membership id. */
  id: string;
}

export function encodeAppUserCursor(cursor: AppUserCursor): string {
  // JSON, not a separator: names can contain any character.
  return Buffer.from(JSON.stringify([cursor.name, cursor.id])).toString(
    'base64url',
  );
}

/** Returns null for anything that isn't a cursor produced by encodeAppUserCursor. */
export function decodeAppUserCursor(value: string): AppUserCursor | null {
  try {
    const parsed: unknown = JSON.parse(
      Buffer.from(value, 'base64url').toString('utf8'),
    );
    if (
      Array.isArray(parsed) &&
      parsed.length === 2 &&
      typeof parsed[0] === 'string' &&
      typeof parsed[1] === 'string' &&
      /^[0-9a-f-]{36}$/i.test(parsed[1])
    ) {
      return { name: parsed[0], id: parsed[1] };
    }
  } catch {
    // Not base64url JSON: not ours.
  }
  return null;
}
