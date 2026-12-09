import { Module } from '@nestjs/common';
import { OrderToolsService } from './order-tools.service.js';
import { OrdersController } from './orders.controller.js';
import { OrdersService } from './orders.service.js';

/** Spec 008: pedidos del consumidor (ADR-0010). */
@Module({
  controllers: [OrdersController],
  providers: [OrderToolsService, OrdersService],
  exports: [OrderToolsService],
})
export class OrdersModule {}
