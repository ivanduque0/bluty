import { ApiProperty } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import type {
  AppUserMembershipPage,
  AppUserMembershipRow,
} from '../../application/ports/app-user-directory.js';
import { MAX_APP_USERS_PAGE_SIZE } from '../../application/use-cases/list-app-users.use-case.js';
import { encodeAppUserCursor } from '../../domain/app-user-cursor.js';
import {
  MEMBERSHIP_ROLES,
  type MembershipRole,
} from '../../domain/membership.js';

export class AppUsersQueryDto {
  /**
   * Name or phone of the person, or part of it. Names match ignoring accents and case
   * ("maria" finds "María"); phones by their digits, in any format ("0412-123-4567").
   * Without a search or a contract, nothing is listed.
   * @example "María"
   */
  @IsOptional()
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MinLength(2)
  @MaxLength(60)
  search?: string;

  /** Only memberships in this contract. */
  @IsOptional()
  @IsUUID()
  contractId?: string;

  /** From the previous page's `nextCursor`. */
  @IsOptional()
  @IsString()
  @MaxLength(400)
  cursor?: string;

  /** @example 50 */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_APP_USERS_PAGE_SIZE)
  limit?: number;
}

/** One membership of an app user: a person in two units shows as two of these. */
export class AppUserMembershipDto {
  membershipId: string;

  @ApiProperty({ enum: MEMBERSHIP_ROLES })
  role: MembershipRole;

  suspended: boolean;

  unitId: string;

  /** @example "Apt 4B" */
  unitLabel: string;

  contractId: string;

  /** @example "Torres del Parque" */
  contractName: string;

  /** App user id, as used by /cms/app-users/{userId}/devices. */
  userId: string;

  /** @example "María Gómez" */
  fullName: string;

  /** @example "+584121234567" */
  phone: string;

  email: string | null;

  static from(row: AppUserMembershipRow): AppUserMembershipDto {
    return { ...row };
  }
}

export class AppUserMembershipPageDto {
  /** Alphabetical by person; a person's memberships come together. */
  @ApiProperty({ type: [AppUserMembershipDto] })
  items: AppUserMembershipDto[];

  /** Pass as `cursor` for the next page; null on the last one. */
  nextCursor: string | null;

  static from(page: AppUserMembershipPage): AppUserMembershipPageDto {
    return {
      items: page.items.map(AppUserMembershipDto.from),
      nextCursor: page.nextCursor ? encodeAppUserCursor(page.nextCursor) : null,
    };
  }
}
