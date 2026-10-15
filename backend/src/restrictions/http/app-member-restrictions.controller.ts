import {
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseEnumPipe,
  ParseUUIDPipe,
  Put,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiParam,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { AppPrincipal } from '../../app-auth/application/ports/app-access-token-issuer.js';
import { AppJwtGuard } from '../../app-auth/http/app-jwt.guard.js';
import { CurrentAppPrincipal } from '../../app-auth/http/current-app-principal.decorator.js';
import { ResolveActingPrimaryUseCase } from '../../memberships/application/use-cases/resolve-acting-primary.use-case.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { APP_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  LiftGateRestrictionUseCase,
  LiftServiceRestrictionUseCase,
  ListRestrictionsUseCase,
  RestrictGateUseCase,
  RestrictServiceUseCase,
  type TargetPath,
} from '../application/use-cases/restriction.use-cases.js';
import { SERVICES, type Service } from '../domain/restriction.js';
import { RestrictionsAtLevelDto } from './dto/restriction.dto.js';
import { RestrictionsErrorFilter } from './restrictions-error.filter.js';

const SERVICE_ENUM = Object.fromEntries(SERVICES.map((s) => [s, s]));
const uuid = () => new ParseUUIDPipe();

/**
 * A primary member restricts gates and services for the secondary members and employees
 * of their unit (member level only). Restrictions set by the administration can't be
 * lifted from here: each restriction's `createdByType` tells the app which ones.
 */
@ApiTags('App: member restrictions')
@ApiBearerAuth(APP_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({
  type: DomainErrorResponseDto,
  description:
    'NOT_PRIMARY_OF_UNIT, MEMBER_NOT_MANAGEABLE (primary members) or SET_BY_ADMINISTRATION',
})
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description:
    'CONTRACT_NOT_FOUND, UNIT_NOT_FOUND, MEMBERSHIP_NOT_FOUND, GATE_NOT_FOUND or RESTRICTION_NOT_FOUND',
})
@Controller(
  'app/contracts/:contractId/units/:unitId/members/:membershipId/restrictions',
)
@UseGuards(AppJwtGuard)
@UseFilters(RestrictionsErrorFilter)
export class AppMemberRestrictionsController {
  constructor(
    private readonly actingPrimary: ResolveActingPrimaryUseCase,
    private readonly listRestrictions: ListRestrictionsUseCase,
    private readonly restrictGate: RestrictGateUseCase,
    private readonly liftGateRestriction: LiftGateRestrictionUseCase,
    private readonly restrictService: RestrictServiceUseCase,
    private readonly liftServiceRestriction: LiftServiceRestrictionUseCase,
  ) {}

  /** Restrictions set for this member (not the unit's or the building's). */
  @Get()
  async list(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
  ): Promise<RestrictionsAtLevelDto> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    return RestrictionsAtLevelDto.from(
      await this.listRestrictions.execute(
        { contractId, unitId, membershipId },
        actor,
      ),
    );
  }

  /** This member can't use this gate. Idempotent. Audited. */
  @Put('gates/:gateId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async restrictGateFor(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    await this.restrictGate.execute(
      actor,
      path(contractId, unitId, membershipId),
      gateId,
    );
  }

  /** Not allowed for restrictions set by the administration. Audited. */
  @Delete('gates/:gateId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async liftGate(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    await this.liftGateRestriction.execute(
      actor,
      path(contractId, unitId, membershipId),
      gateId,
    );
  }

  /** This member can't use this service. Idempotent. Audited. */
  @Put('services/:service')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  async restrictServiceFor(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('service', new ParseEnumPipe(SERVICE_ENUM)) service: Service,
  ): Promise<void> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    await this.restrictService.execute(
      actor,
      path(contractId, unitId, membershipId),
      service,
    );
  }

  /** Not allowed for restrictions set by the administration. Audited. */
  @Delete('services/:service')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  async liftService(
    @CurrentAppPrincipal() principal: AppPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('service', new ParseEnumPipe(SERVICE_ENUM)) service: Service,
  ): Promise<void> {
    const actor = await this.actingPrimary.execute(
      principal.userId,
      contractId,
      unitId,
    );
    await this.liftServiceRestriction.execute(
      actor,
      path(contractId, unitId, membershipId),
      service,
    );
  }
}

function path(
  contractId: string,
  unitId: string,
  membershipId: string,
): TargetPath {
  return { contractId, unitId, membershipId };
}
