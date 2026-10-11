import type { AppUser } from '../../domain/membership.js';

export interface NewAppUser {
  fullName: string;
  /** E.164. */
  phone: string;
  email: string | null;
}

export abstract class AppUserRepository {
  abstract findByPhone(phone: string): Promise<AppUser | null>;
  abstract existsByEmail(email: string): Promise<boolean>;
  /** Throws AppUserEmailTakenError if the email is already used. */
  abstract create(user: NewAppUser): Promise<AppUser>;
}
