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
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { CmsRolesGuard } from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  AddMemberUseCase,
  ListMembersUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
} from '../application/use-cases/member.use-cases.js';
import {
  AddMemberDto,
  MemberResponseDto,
  UpdateMemberDto,
} from './dto/member.dto.js';
import { MembershipsErrorFilter } from './memberships-error.filter.js';

@ApiTags('Members')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND, UNIT_NOT_FOUND or MEMBERSHIP_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/units/:unitId/members')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(MembershipsErrorFilter)
export class MembersController {
  constructor(
    private readonly addMember: AddMemberUseCase,
    private readonly listMembers: ListMembersUseCase,
    private readonly updateMember: UpdateMemberUseCase,
    private readonly suspendMember: SuspendMemberUseCase,
    private readonly reactivateMember: ReactivateMemberUseCase,
    private readonly removeMember: RemoveMemberUseCase,
  ) {}

  /**
   * Add a person to the unit. Access at any time unless a schedule is sent. Reuses the
   * app user if the phone already exists. Fails if the unit is at the contract's limit
   * for the role (suspended members count). Audited.
   */
  @Post()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body, INVALID_PHONE or INVALID_SCHEDULE',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBER_LIMIT_EXCEEDED, MEMBER_ALREADY_IN_UNIT or EMAIL_TAKEN',
  })
  async add(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Body() body: AddMemberDto,
  ): Promise<MemberResponseDto> {
    return MemberResponseDto.from(
      await this.addMember.execute(actor, contractId, unitId, body),
    );
  }

  /** List the unit's members (including suspended ones), ordered by name. */
  @Get()
  async list(
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
  ): Promise<MemberResponseDto[]> {
    return (await this.listMembers.execute(contractId, unitId)).map(
      MemberResponseDto.from,
    );
  }

  /** Change a member's role and/or schedule. A new role must fit within its limit. Audited. */
  @Patch(':membershipId')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or INVALID_SCHEDULE',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBER_LIMIT_EXCEEDED',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
    @Body() body: UpdateMemberDto,
  ): Promise<MemberResponseDto> {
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

  /** Suspend a member: no access, but they keep their slot. Audited. */
  @Post(':membershipId/suspend')
  @HttpCode(HttpStatus.OK)
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBERSHIP_ALREADY_SUSPENDED',
  })
  async suspend(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<MemberResponseDto> {
    return MemberResponseDto.from(
      await this.suspendMember.execute(actor, contractId, unitId, membershipId),
    );
  }

  /** Reactivate a suspended member. Audited. */
  @Post(':membershipId/reactivate')
  @HttpCode(HttpStatus.OK)
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'MEMBERSHIP_NOT_SUSPENDED',
  })
  async reactivate(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<MemberResponseDto> {
    return MemberResponseDto.from(
      await this.reactivateMember.execute(
        actor,
        contractId,
        unitId,
        membershipId,
      ),
    );
  }

  /** Remove a member from the unit (soft delete): access ends, the slot is freed. Audited. */
  @Delete(':membershipId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ): Promise<void> {
    return this.removeMember.execute(actor, contractId, unitId, membershipId);
  }
}
