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
import { rulesToWindows } from '../../domain/schedule-window.js';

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
  /** @example "María Gómez" */
  @Transform(trim)
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  fullName: string;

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
