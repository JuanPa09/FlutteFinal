import { Body, Controller, Param, Post, Res } from '@nestjs/common';
import type { Response } from 'express';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { TestChatDto } from './dto/chat.dto.js';
import { SseStream } from './sse.js';
import { TestChatService } from './test-chat.service.js';

/** Spec 006, CA-25 a CA-28: el admin prueba su agente desde la vista previa (plan §4.2). */
@Roles('ADMIN')
@Controller('agents/:id/test-chat')
export class TestChatController {
  constructor(private readonly testChat: TestChatService) {}

  @Post()
  async start(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Body() dto: TestChatDto,
    @Res() res: Response,
  ): Promise<void> {
    const prepared = await this.testChat.prepare(user.id, id, dto);
    this.testChat.stream(prepared, new SseStream(res));
  }
}
