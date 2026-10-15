import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { AppUserThrottlerGuard } from '../../app-auth/http/app-user-throttler.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  AddMemberUseCase,
  ListMembersUseCase,
  LookupMemberPhoneUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
} from '../application/use-cases/member.use-cases.js';
import { ResolveActingPrimaryUseCase } from '../application/use-cases/resolve-acting-primary.use-case.js';
import {
  AddMemberDto,
  MemberResponseDto,
  PhoneLookupQueryDto,
  PhoneLookupResponseDto,
  UpdateMemberDto,
} from './dto/member.dto.js';
import { MembershipsErrorFilter } from './memberships-error.filter.js';

/** Phone lookups reveal (partial) names, so they are limited per user. */
const LOOKUP_RATE_LIMIT = { default: { limit: 20, ttl: 60 * 60_000 } };

/**
 * Self-management from the app (docs/architecture.md, section 4.4): a primary member
 * manages the secondary members and employees of their own unit. Same rules as the CMS
 * (limits, schedules), plus: primaries are CMS-only, and what the administration
 * suspended can't be undone here. Changes are audited with the primary's membership as
 * the actor.
 */
@ApiTags('App: unit members')
@ApiBearerAuth(APP_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({
  type: DomainErrorResponseDto,
  description:
    'NOT_PRIMARY_OF_UNIT, MEMBER_NOT_MANAGEABLE (primary members) or SET_BY_ADMINISTRATION',
})
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND, UNIT_NOT_FOUND or MEMBERSHIP_NOT_FOUND',
})
@Controller('app/contracts/:contractId/units/:unitId/members')
@UseGuards(AppJwtGuard)
@UseFilters(MembershipsErrorFilter)
export class AppMembersController {
  constructor(
    private readonly actingPrimary: ResolveActingPrimaryUseCase,
    private readonly addMember: AddMemberUseCase,
    private readonly listMembers: ListMembersUseCase,
    private readonly updateMember: UpdateMemberUseCase,
    private readonly suspendMember: SuspendMemberUseCase,
    private readonly reactivateMember: ReactivateMemberUseCase,
    private readonly removeMember: RemoveMemberUseCase,
    private readonly lookupPhone: LookupMemberPhoneUseCase,
  ) {}

  /** Members of the unit, primaries included (read-only for them), ordered by name. */
  @Get()
  async list(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
  ): Promise<MemberResponseDto[]> {
    await this.actingPrimary.execute(principal.userId, contractId, unitId);
    return (await this.listMembers.execute(contractId, unitId)).map(
      MemberResponseDto.from,
    );
  }

  /**
   * First step of adding a member. An existing account is shown by a partial name
   * ("María G."), enough to recognise them without revealing names from phone numbers.
   * Limited to 20 lookups per hour per user.
   */
  @Get('lookup')
  @UseGuards(AppUserThrottlerGuard)
  @Throttle(LOOKUP_RATE_LIMIT)
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'INVALID_PHONE',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  async lookup(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Query() query: PhoneLookupQueryDto,
  ): Promise<PhoneLookupResponseDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return PhoneLookupResponseDto.partial(
      await this.lookupPhone.execute(actor, contractId, unitId, query.phone),
    );
  }

  /** Add a secondary member or employee. Same limits as the CMS. Audited. */
  @Post()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description:
      'Invalid body, INVALID_PHONE, INVALID_SCHEDULE or FULL_NAME_REQUIRED',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBER_LIMIT_EXCEEDED, MEMBER_ALREADY_IN_UNIT or EMAIL_TAKEN',
  })
  async add(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Body() body: AddMemberDto,
  ): Promise<MemberResponseDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return MemberResponseDto.from(
      await this.addMember.execute(actor, contractId, unitId, body),
    );
  }

  /** Change between secondary and employee, and/or the schedule. Audited. */
  @Patch(':membershipId')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBER_LIMIT_EXCEEDED',
  })
  async update(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
    @Body() body: UpdateMemberDto,
  ): Promise<MemberResponseDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return MemberResponseDto.from(
      await this.updateMember.execute(
        actor,
        contractId,
        unitId,
        membershipId,
        body,
      ),
    );
  }

  /** The member can't open gates until reactivated. Audited. */
  @Post(':membershipId/suspend')
  @HttpCode(HttpStatus.OK)
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBERSHIP_ALREADY_SUSPENDED',
  })
  async suspend(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<MemberResponseDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return MemberResponseDto.from(
      await this.suspendMember.execute(actor, contractId, unitId, membershipId),
    );
  }

  /** Not allowed when the administration suspended the member. Audited. */
  @Post(':membershipId/reactivate')
  @HttpCode(HttpStatus.OK)
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBERSHIP_NOT_SUSPENDED',
  })
  async reactivate(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<MemberResponseDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return MemberResponseDto.from(
      await this.reactivateMember.execute(
        actor,
        contractId,
        unitId,
        membershipId,
      ),
    );
  }

  /** Remove a secondary member or employee from the unit (soft delete). Audited. */
  @Delete(':membershipId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async remove(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<void> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    await this.removeMember.execute(actor, contractId, unitId, membershipId);
  }
}
