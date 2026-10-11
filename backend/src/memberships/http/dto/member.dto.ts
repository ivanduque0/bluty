import { ApiProperty } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsEmail,
  IsIn,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';
import {
  DAYS_OF_WEEK,
  type DayOfWeek,
} from '../../../access/domain/schedule.js';
import {
  MEMBERSHIP_ROLES,
  type MembershipRole,
  type MembershipWithUser,
  type ScheduleMode,
} from '../../domain/membership.js';
import type { AuditActorType } from '../../../shared/application/ports/audit-trail.js';
import { partialName } from '../../domain/member-permissions.js';
import { rulesToWindows } from '../../domain/schedule-window.js';
import type { PhoneLookup } from '../../application/use-cases/member.use-cases.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** A weekly time window in the contract's time zone. */
export class ScheduleWindowDto {
  @ApiProperty({ enum: DAYS_OF_WEEK, example: 'monday' })
  @IsIn(DAYS_OF_WEEK)
  dayOfWeek: DayOfWeek;

  /** @example "08:00" */
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/, { message: 'start must be HH:mm' })
  start: string;

  /**
   * "24:00" means end of day. An end earlier than the start crosses midnight
   * (e.g. 22:00–06:00) and is stored as two rules.
   * @example "17:00"
   */
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$|^24:00$/, {
    message: 'end must be HH:mm',
  })
  end: string;
}

export class AddMemberDto {
  /**
   * Required when no app user has the phone yet (see the phone lookup). Ignored for an
   * existing user, who keeps their name.
   * @example "María Gómez"
   */
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  fullName?: string | null;

  /**
   * App login. Numbers without a country code are read as Venezuelan. If an app user
   * already has this phone, that account is reused as is.
   * @example "0412-123-4567"
   */
  @IsString()
  @MaxLength(32)
  phone: string;

  /** @example "maria@example.com" */
  @IsOptional()
  @Transform(trim)
  @IsEmail()
  @MaxLength(254)
  email?: string | null;

  @ApiProperty({ enum: MEMBERSHIP_ROLES, example: 'employee' })
  @IsIn(MEMBERSHIP_ROLES)
  role: MembershipRole;

  /**
   * Omit for access at any time (the default). Not allowed for primary members.
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(50)
  @ValidateNested({ each: true })
  @Type(() => ScheduleWindowDto)
  schedule?: ScheduleWindowDto[] | null;
}

export class UpdateMemberDto {
  @ApiProperty({ enum: MEMBERSHIP_ROLES, required: false })
  @IsOptional()
  @IsIn(MEMBERSHIP_ROLES)
  role?: MembershipRole;

  /**
   * Omit to keep the current schedule; null or [] for access at any time.
   * Changing to primary always removes the schedule.
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(50)
  @ValidateNested({ each: true })
  @Type(() => ScheduleWindowDto)
  schedule?: ScheduleWindowDto[] | null;
}

export class MemberUserDto {
  /** @example "1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e" */
  id: string;

  /** @example "María Gómez" */
  fullName: string;

  /** @example "+584121234567" */
  phone: string;

  /** @example "maria@example.com" */
  email: string | null;
}

export class MemberResponseDto {
  /** Membership id. */
  id: string;

  unitId: string;

  @ApiProperty({ enum: MEMBERSHIP_ROLES })
  role: MembershipRole;

  @ApiProperty({ enum: ['always', 'scheduled'] })
  scheduleMode: ScheduleMode;

  /** Empty when scheduleMode is "always". */
  @ApiProperty({ type: [ScheduleWindowDto] })
  schedule: ScheduleWindowDto[];

  suspended: boolean;

  suspendedAt: Date | null;

  /** Who suspended the member. Primary members can't reactivate a suspension by the administration. */
  @ApiProperty({ enum: ['cms_user', 'member'], nullable: true })
  suspendedBy: AuditActorType | null;

  createdAt: Date;

  user: MemberUserDto;

  static from(membership: MembershipWithUser): MemberResponseDto {
    const { user } = membership;
    return {
      id: membership.id,
      unitId: membership.unitId,
      role: membership.role,
      scheduleMode: membership.scheduleMode,
      schedule: rulesToWindows(membership.scheduleRules),
      suspended: membership.suspendedAt !== null,
      suspendedAt: membership.suspendedAt,
      suspendedBy: membership.suspendedByType,
      createdAt: membership.createdAt,
      user: {
        id: user.id,
        fullName: user.fullName,
        phone: user.phone,
        email: user.email,
      },
    };
  }
}

export class PhoneLookupQueryDto {
  /**
   * Numbers without a country code are read as Venezuelan.
   * @example "0412-123-4567"
   */
  @IsString()
  @MaxLength(32)
  phone: string;
}

/** First step of adding a member: whether the phone already has an account. */
export class PhoneLookupResponseDto {
  /**
   * The number as it will be stored.
   * @example "+584121234567"
   */
  phone: string;

  /**
   * Name of the existing account with this phone, or null if there is none (then a name
   * must be sent when adding). The app only gets a partial name, e.g. "María G.".
   * @example "María Gómez"
   */
  existingUserName: string | null;

  /** The person is already a member of this unit. */
  alreadyInUnit: boolean;

  static from(lookup: PhoneLookup): PhoneLookupResponseDto {
    return {
      phone: lookup.phone,
      existingUserName: lookup.user?.fullName ?? null,
      alreadyInUnit: lookup.alreadyInUnit,
    };
  }

  /** For the app: never reveals a full name from a phone number. */
  static partial(lookup: PhoneLookup): PhoneLookupResponseDto {
    return {
      ...PhoneLookupResponseDto.from(lookup),
      existingUserName: lookup.user ? partialName(lookup.user.fullName) : null,
    };
  }
}
