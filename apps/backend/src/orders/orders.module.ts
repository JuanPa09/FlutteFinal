import { Module } from '@nestjs/common';
import { BusinessOrdersController } from './business-orders.controller.js';
import { BusinessOrdersService } from './business-orders.service.js';
import { OrderToolsService } from './order-tools.service.js';
import { OrdersController } from './orders.controller.js';
import { OrdersService } from './orders.service.js';

/** Specs 008 y 009: pedidos del consumidor (ADR-0010) y del admin (ADR-0011). */
@Module({
  controllers: [OrdersController, BusinessOrdersController],
  providers: [BusinessOrdersService, OrderToolsService, OrdersService],
  exports: [OrderToolsService],
})
export class OrdersModule {}
