import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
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
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { byCmsUser, perMinute } from '../../cms-auth/http/cms-rate-limits.js';
import {
  CmsRoles,
  CmsRolesGuard,
} from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  CreateDeviceNetworkUseCase,
  DeleteDeviceNetworkUseCase,
  ListDeviceNetworksUseCase,
  UpdateDeviceNetworkUseCase,
  ViewDeviceNetworkPasswordUseCase,
} from '../application/use-cases/device-network.use-cases.js';
import { DevicesErrorFilter } from './devices-error.filter.js';
import { ProvisioningRequestDto } from './dto/controller-device.dto.js';
import {
  CreateDeviceNetworkDto,
  DeviceNetworkResponseDto,
  NetworkPasswordDto,
  UpdateDeviceNetworkDto,
} from './dto/device-network.dto.js';

const uuid = () => new ParseUUIDPipe();

/**
 * Wi-Fi networks of a contract's site that its controllers and actuators join (ADR-0014).
 * The password is stored encrypted and only comes back through `POST …/password` or
 * provisioning data, with the caller's password. Super admins only, like devices.
 */
@ApiTags('Device networks')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({
  description:
    'Only super admins manage devices; technicians only read what a board needs',
})
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND or NETWORK_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/device-networks')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@CmsRoles('super_admin')
@UseFilters(DevicesErrorFilter)
export class DeviceNetworksController {
  constructor(
    private readonly createNetwork: CreateDeviceNetworkUseCase,
    private readonly listNetworks: ListDeviceNetworksUseCase,
    private readonly updateNetwork: UpdateDeviceNetworkUseCase,
    private readonly deleteNetwork: DeleteDeviceNetworkUseCase,
    private readonly viewPassword: ViewDeviceNetworkPasswordUseCase,
  ) {}

  /** Add a network. Audited, without the password. */
  @Post()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body, INVALID_NETMASK or INVALID_GATEWAY',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'NETWORK_NAME_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Body() body: CreateDeviceNetworkDto,
  ): Promise<DeviceNetworkResponseDto> {
    return DeviceNetworkResponseDto.from(
      await this.createNetwork.execute(actor, contractId, body),
    );
  }

  /** List a contract's networks, ordered by name, without passwords. */
  @Get()
  @CmsRoles('super_admin', 'technician')
  async list(
    @Param('contractId', uuid()) contractId: string,
  ): Promise<DeviceNetworkResponseDto[]> {
    return (await this.listNetworks.execute(contractId)).map(
      DeviceNetworkResponseDto.from,
    );
  }

  /**
   * Change any field; the password only when sent. Audited with before/after, and only
   * whether the password changed.
   */
  @Patch(':networkId')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body, INVALID_NETMASK or INVALID_GATEWAY',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'NETWORK_NAME_TAKEN or DEVICE_IP_OUTSIDE_NETWORK',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('networkId', uuid()) networkId: string,
    @Body() body: UpdateDeviceNetworkDto,
  ): Promise<DeviceNetworkResponseDto> {
    return DeviceNetworkResponseDto.from(
      await this.updateNetwork.execute(actor, contractId, networkId, {
        ...body,
      }),
    );
  }

  /** Delete a network no device is anchored to. Audited. */
  @Delete(':networkId')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'NETWORK_IN_USE',
  })
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('networkId', uuid()) networkId: string,
  ): Promise<void> {
    return this.deleteNetwork.execute(actor, contractId, networkId);
  }

  /**
   * The network's Wi-Fi password, e.g. to set up the access point (ADR-0014). Confirms the
   * caller's password and is rate-limited per user like provisioning data. Audited,
   * without the value.
   */
  @Post(':networkId/password')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  @UseGuards(ThrottlerGuard)
  @Throttle(perMinute(byCmsUser))
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or WRONG_CURRENT_PASSWORD',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  async password(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('networkId', uuid()) networkId: string,
    @Body() body: ProvisioningRequestDto,
  ): Promise<NetworkPasswordDto> {
    return {
      password: await this.viewPassword.execute(
        actor,
        contractId,
        networkId,
        body.currentPassword,
      ),
    };
  }
}
