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
  CreateUnitUseCase,
  DeleteUnitUseCase,
  ListUnitsUseCase,
  RenameUnitUseCase,
} from '../application/use-cases/unit.use-cases.js';
import { UnitsErrorFilter } from './units-error.filter.js';
import { UnitInputDto, UnitResponseDto } from './dto/unit.dto.js';

@ApiTags('Units')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND or UNIT_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/units')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(UnitsErrorFilter)
export class UnitsController {
  constructor(
    private readonly createUnit: CreateUnitUseCase,
    private readonly listUnits: ListUnitsUseCase,
    private readonly renameUnit: RenameUnitUseCase,
    private readonly deleteUnit: DeleteUnitUseCase,
  ) {}

  /** Add a unit (apartment) to a contract. Audited. */
  @Post()
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'UNIT_LABEL_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Body() body: UnitInputDto,
  ): Promise<UnitResponseDto> {
    return UnitResponseDto.from(
      await this.createUnit.execute(actor, contractId, body.label),
    );
  }

  /** List a contract's active units, ordered by label. */
  @Get()
  async list(
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
  ): Promise<UnitResponseDto[]> {
    return (await this.listUnits.execute(contractId)).map(UnitResponseDto.from);
  }

  /** Rename a unit. Audited with before/after. */
  @Patch(':unitId')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'UNIT_LABEL_TAKEN',
  })
  async rename(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
    @Body() body: UnitInputDto,
  ): Promise<UnitResponseDto> {
    return UnitResponseDto.from(
      await this.renameUnit.execute(actor, contractId, unitId, body.label),
    );
  }

  /** Soft-delete a unit. Audited. */
  @Delete(':unitId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('unitId', new ParseUUIDPipe()) unitId: string,
  ): Promise<void> {
    return this.deleteUnit.execute(actor, contractId, unitId);
  }
}
