import { Module } from '@nestjs/common';
import { OrderToolsService } from './order-tools.service.js';

/** Spec 008: pedidos del consumidor (ADR-0010). */
@Module({
  providers: [OrderToolsService],
  exports: [OrderToolsService],
})
export class OrdersModule {}
