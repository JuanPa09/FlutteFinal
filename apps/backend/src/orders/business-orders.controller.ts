import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { BusinessOrdersService } from './business-orders.service.js';
import { ListBusinessOrdersQueryDto } from './dto/orders.dto.js';
import type {
  BusinessOrderSummaryView,
  BusinessOrderView,
} from './orders.types.js';
import { OrderErrors } from './orders.types.js';

/** Spec 009, plan §5.1: solo el admin, y solo los pedidos de sus agentes. */
@Roles('ADMIN')
@Controller('business/orders')
export class BusinessOrdersController {
  constructor(private readonly orders: BusinessOrdersService) {}

  @Get()
  list(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: ListBusinessOrdersQueryDto,
  ): Promise<{
    orders: BusinessOrderSummaryView[];
    nextCursor: string | null;
  }> {
    return this.orders.list(user.id, query);
  }

  @Get('pending-count')
  pendingCount(
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<{ pending: number }> {
    return this.orders.pendingCount(user.id);
  }

  @Get(':id')
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id', new ParseUUIDPipe({ exceptionFactory: OrderErrors.notFound }))
    id: string,
  ): Promise<BusinessOrderView> {
    return this.orders.get(user.id, id);
  }
}
