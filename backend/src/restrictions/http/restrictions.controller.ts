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
  ApiNotFoundResponse,
  ApiParam,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { CmsRolesGuard } from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { cmsActor } from '../../shared/application/actor.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  GetMemberAccessUseCase,
  LiftGateRestrictionUseCase,
  LiftServiceRestrictionUseCase,
  ListRestrictionsUseCase,
  RestrictGateUseCase,
  RestrictServiceUseCase,
  type TargetPath,
} from '../application/use-cases/restriction.use-cases.js';
import { SERVICES, type Service } from '../domain/restriction.js';
import {
  EffectiveAccessDto,
  RestrictionsAtLevelDto,
} from './dto/restriction.dto.js';
import { RestrictionsErrorFilter } from './restrictions-error.filter.js';

const SERVICE_ENUM = Object.fromEntries(SERVICES.map((s) => [s, s]));
const serviceParam = () => new ParseEnumPipe(SERVICE_ENUM);
const uuid = () => new ParseUUIDPipe();

/** The three levels share the same routes under different prefixes. */
const CONTRACT = 'cms/contracts/:contractId';
const UNIT = `${CONTRACT}/units/:unitId`;
const MEMBER = `${UNIT}/members/:membershipId`;

/**
 * Gates and services are allowed by default; a restriction at any level denies, and
 * lower levels can't re-enable what a higher one restricts (ADR-0005). PUT is
 * idempotent: restricting something already restricted at that level changes nothing.
 */
@ApiTags('Restrictions')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description:
    'CONTRACT_NOT_FOUND, UNIT_NOT_FOUND, MEMBERSHIP_NOT_FOUND, GATE_NOT_FOUND or RESTRICTION_NOT_FOUND',
})
@Controller()
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(RestrictionsErrorFilter)
export class RestrictionsController {
  constructor(
    private readonly restrictGate: RestrictGateUseCase,
    private readonly liftGateRestriction: LiftGateRestrictionUseCase,
    private readonly restrictService: RestrictServiceUseCase,
    private readonly liftServiceRestriction: LiftServiceRestrictionUseCase,
    private readonly listRestrictions: ListRestrictionsUseCase,
    private readonly getMemberAccess: GetMemberAccessUseCase,
  ) {}

  // --- Contract level: the whole building -------------------------------------

  /** Restrictions set for the whole contract. */
  @Get(`${CONTRACT}/restrictions`)
  async listForContract(
    @Param('contractId', uuid()) contractId: string,
  ): Promise<RestrictionsAtLevelDto> {
    return RestrictionsAtLevelDto.from(
      await this.listRestrictions.execute({ contractId }),
    );
  }

  /** Nobody in the contract can use this gate. */
  @Put(`${CONTRACT}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  async restrictGateForContract(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    await this.restrictGate.execute(
      cmsActor(principal),
      { contractId },
      gateId,
    );
  }

  @Delete(`${CONTRACT}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  liftGateForContract(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    return this.liftGateRestriction.execute(
      cmsActor(principal),
      { contractId },
      gateId,
    );
  }

  /** Nobody in the contract can use this service (e.g. remote opening). */
  @Put(`${CONTRACT}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  async restrictServiceForContract(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    await this.restrictService.execute(
      cmsActor(principal),
      { contractId },
      service,
    );
  }

  @Delete(`${CONTRACT}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  liftServiceForContract(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    return this.liftServiceRestriction.execute(
      cmsActor(principal),
      { contractId },
      service,
    );
  }

  // --- Unit level: everyone in an apartment -----------------------------------

  /** Restrictions set for the unit. */
  @Get(`${UNIT}/restrictions`)
  async listForUnit(
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
  ): Promise<RestrictionsAtLevelDto> {
    return RestrictionsAtLevelDto.from(
      await this.listRestrictions.execute({ contractId, unitId }),
    );
  }

  /** Nobody in the unit can use this gate. */
  @Put(`${UNIT}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  async restrictGateForUnit(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    await this.restrictGate.execute(
      cmsActor(principal),
      { contractId, unitId },
      gateId,
    );
  }

  @Delete(`${UNIT}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  liftGateForUnit(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    return this.liftGateRestriction.execute(
      cmsActor(principal),
      { contractId, unitId },
      gateId,
    );
  }

  /** Nobody in the unit can use this service. */
  @Put(`${UNIT}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  async restrictServiceForUnit(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    await this.restrictService.execute(
      cmsActor(principal),
      { contractId, unitId },
      service,
    );
  }

  @Delete(`${UNIT}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  liftServiceForUnit(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    return this.liftServiceRestriction.execute(
      cmsActor(principal),
      { contractId, unitId },
      service,
    );
  }

  // --- Member level: one person in one unit ------------------------------------

  /** Restrictions set for this member. */
  @Get(`${MEMBER}/restrictions`)
  async listForMember(
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
  ): Promise<RestrictionsAtLevelDto> {
    return RestrictionsAtLevelDto.from(
      await this.listRestrictions.execute(
        memberPath(contractId, unitId, membershipId),
      ),
    );
  }

  /** This member can't use this gate. */
  @Put(`${MEMBER}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  async restrictGateForMember(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    await this.restrictGate.execute(
      cmsActor(principal),
      memberPath(contractId, unitId, membershipId),
      gateId,
    );
  }

  @Delete(`${MEMBER}/restrictions/gates/:gateId`)
  @HttpCode(HttpStatus.NO_CONTENT)
  liftGateForMember(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('gateId', uuid()) gateId: string,
  ): Promise<void> {
    return this.liftGateRestriction.execute(
      cmsActor(principal),
      memberPath(contractId, unitId, membershipId),
      gateId,
    );
  }

  /** This member can't use this service. */
  @Put(`${MEMBER}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  async restrictServiceForMember(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    await this.restrictService.execute(
      cmsActor(principal),
      memberPath(contractId, unitId, membershipId),
      service,
    );
  }

  @Delete(`${MEMBER}/restrictions/services/:service`)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiParam({ name: 'service', enum: SERVICES })
  liftServiceForMember(
    @CurrentCmsPrincipal() principal: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
    @Param('service', serviceParam()) service: Service,
  ): Promise<void> {
    return this.liftServiceRestriction.execute(
      cmsActor(principal),
      memberPath(contractId, unitId, membershipId),
      service,
    );
  }

  /**
   * What the member can actually use after combining contract, unit and member
   * restrictions, and which level blocks each item. Schedules and suspension are not
   * part of this view.
   */
  @Get(`${MEMBER}/access`)
  async memberAccess(
    @Param('contractId', uuid()) contractId: string,
    @Param('unitId', uuid()) unitId: string,
    @Param('membershipId', uuid()) membershipId: string,
  ): Promise<EffectiveAccessDto> {
    return EffectiveAccessDto.from(
      await this.getMemberAccess.execute({ contractId, unitId, membershipId }),
    );
  }
}

function memberPath(
  contractId: string,
  unitId: string,
  membershipId: string,
): TargetPath {
  return { contractId, unitId, membershipId };
}
