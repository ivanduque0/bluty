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
  ApiNotFoundResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import {
  CmsRoles,
  CmsRolesGuard,
} from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import {
  DomainErrorResponseDto,
  ValidationErrorResponseDto,
} from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  CreateContractUseCase,
  DeleteContractUseCase,
  GetContractUseCase,
  ListContractsUseCase,
  UpdateContractUseCase,
} from '../application/use-cases/contract.use-cases.js';
import { ContractsErrorFilter } from './contracts-error.filter.js';
import {
  ContractResponseDto,
  CreateContractDto,
  UpdateContractDto,
} from './dto/contract.dto.js';

/** Contracts are managed by super admins and staff alike; technicians only list them. */
@ApiTags('Contracts')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@Controller('cms/contracts')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(ContractsErrorFilter)
export class ContractsController {
  constructor(
    private readonly createContract: CreateContractUseCase,
    private readonly listContracts: ListContractsUseCase,
    private readonly getContract: GetContractUseCase,
    private readonly updateContract: UpdateContractUseCase,
    private readonly deleteContract: DeleteContractUseCase,
  ) {}

  /** Create a contract. Member limits default to 2 per role. Audited. */
  @Post()
  @ApiBadRequestResponse({
    type: ValidationErrorResponseDto,
    description: 'Invalid body, or INVALID_TIME_ZONE',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Body() body: CreateContractDto,
  ): Promise<ContractResponseDto> {
    return ContractResponseDto.from(
      await this.createContract.execute(actor, body),
    );
  }

  /** List active contracts, ordered by name. */
  @Get()
  @CmsRoles('super_admin', 'staff', 'technician')
  async list(): Promise<ContractResponseDto[]> {
    return (await this.listContracts.execute()).map(ContractResponseDto.from);
  }

  /** Get an active contract. */
  @Get(':contractId')
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CONTRACT_NOT_FOUND',
  })
  async get(
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
  ): Promise<ContractResponseDto> {
    return ContractResponseDto.from(await this.getContract.execute(contractId));
  }

  /** Update a contract's details or member limits. Audited with before/after. */
  @Patch(':contractId')
  @ApiBadRequestResponse({
    type: ValidationErrorResponseDto,
    description: 'Invalid body, or INVALID_TIME_ZONE',
  })
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CONTRACT_NOT_FOUND',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Body() body: UpdateContractDto,
  ): Promise<ContractResponseDto> {
    return ContractResponseDto.from(
      await this.updateContract.execute(actor, contractId, body),
    );
  }

  /** Soft-delete a contract; its units and gates become inaccessible. Audited. */
  @Delete(':contractId')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNotFoundResponse({
    type: DomainErrorResponseDto,
    description: 'CONTRACT_NOT_FOUND',
  })
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
  ): Promise<void> {
    return this.deleteContract.execute(actor, contractId);
  }
}
