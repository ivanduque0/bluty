import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import {
  CmsRoles,
  CmsRolesGuard,
} from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { CreateCmsUserUseCase } from '../application/use-cases/create-cms-user.use-case.js';
import { DeleteCmsUserUseCase } from '../application/use-cases/delete-cms-user.use-case.js';
import { ListCmsUsersUseCase } from '../application/use-cases/list-cms-users.use-case.js';
import {
  toCmsUserResponse,
  type CmsUserResponse,
} from './cms-user.response.js';
import { CmsUsersErrorFilter } from './cms-users-error.filter.js';
import { CreateCmsUserDto } from './dto/create-cms-user.dto.js';

@Controller('cms/users')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(CmsUsersErrorFilter)
export class CmsUsersController {
  constructor(
    private readonly listCmsUsers: ListCmsUsersUseCase,
    private readonly createCmsUser: CreateCmsUserUseCase,
    private readonly deleteCmsUser: DeleteCmsUserUseCase,
  ) {}

  @Get()
  async list(): Promise<CmsUserResponse[]> {
    return (await this.listCmsUsers.execute()).map(toCmsUserResponse);
  }

  @Post()
  @CmsRoles('super_admin')
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Body() body: CreateCmsUserDto,
  ): Promise<CmsUserResponse> {
    return toCmsUserResponse(await this.createCmsUser.execute(actor, body));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @CmsRoles('super_admin')
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('id', new ParseUUIDPipe()) id: string,
  ): Promise<void> {
    return this.deleteCmsUser.execute(actor, id);
  }
}
