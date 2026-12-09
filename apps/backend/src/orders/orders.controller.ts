import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { ConfirmOrderDto, ListOrdersQueryDto } from './dto/orders.dto.js';
import { OrdersService } from './orders.service.js';
import type {
  OrderSummaryView,
  OrderView,
  ProposalView,
} from './orders.types.js';
import { OrderErrors } from './orders.types.js';

/** Spec 008, plan §5: solo el consumidor, y solo lo suyo. */
@Roles('CONSUMER')
@Controller('orders')
export class OrdersController {
  constructor(private readonly orders: OrdersService) {}

  /** CA-6 a CA-8: solo el consumidor, desde la app, crea un pedido (RN-0.3). */
  @Post()
  confirm(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: ConfirmOrderDto,
  ): Promise<OrderView> {
    return this.orders.confirm(user.id, dto);
  }

  @Post('proposals/:id/discard')
  @HttpCode(HttpStatus.OK)
  discard(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'id',
      new ParseUUIDPipe({ exceptionFactory: OrderErrors.proposalNotFound }),
    )
    id: string,
  ): Promise<ProposalView> {
    return this.orders.discard(user.id, id);
  }

  @Get()
  list(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: ListOrdersQueryDto,
  ): Promise<{ orders: OrderSummaryView[]; nextCursor: string | null }> {
    return this.orders.list(user.id, query.before);
  }

  @Get('delivery-defaults')
  deliveryDefaults(
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<{ phone: string | null; address: string | null }> {
    return this.orders.deliveryDefaults(user.id);
  }

  @Get(':id')
  get(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id', new ParseUUIDPipe({ exceptionFactory: OrderErrors.notFound }))
    id: string,
  ): Promise<OrderView> {
    return this.orders.get(user.id, id);
  }
}
