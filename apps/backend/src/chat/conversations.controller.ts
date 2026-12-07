import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  Query,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { AuthenticatedUser } from '../auth/decorators/current-user.decorator.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import type {
  ChatMessageView,
  ChatThreadView,
  ConversationSummary,
} from './chat.types.js';
import { ConversationsService } from './conversations.service.js';
import { HistoryQueryDto, SendMessageDto } from './dto/chat.dto.js';
import { ReplyService } from './reply.service.js';
import { SseStream } from './sse.js';

/**
 * Spec 006: el chat del consumidor (plan §4.1). CA-28: un admin no tiene acceso; cada
 * consumidor solo ve sus conversaciones. Las rutas con SSE validan todo antes de abrir el
 * stream, así los errores llegan como JSON normal.
 */
@Roles('CONSUMER')
@Controller('chat')
export class ConversationsController {
  constructor(
    private readonly conversations: ConversationsService,
    private readonly replies: ReplyService,
  ) {}

  @Get('conversations')
  list(@CurrentUser() user: AuthenticatedUser): Promise<ConversationSummary[]> {
    return this.conversations.list(user.id);
  }

  @Get('conversations/:agentId')
  thread(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Query() query: HistoryQueryDto,
  ): Promise<ChatThreadView> {
    return this.conversations.thread(user.id, agentId, query.before);
  }

  @Post('conversations/:agentId/messages')
  async send(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
    @Body() dto: SendMessageDto,
    @Res() res: Response,
  ): Promise<void> {
    const prepared = await this.replies.send(user.id, agentId, dto);
    await this.replies.streamSend(prepared, new SseStream(res));
  }

  @Delete('conversations/:agentId')
  @HttpCode(HttpStatus.NO_CONTENT)
  restart(
    @CurrentUser() user: AuthenticatedUser,
    @Param('agentId') agentId: string,
  ): Promise<void> {
    return this.conversations.restart(user.id, agentId);
  }

  @Get('messages/:id/stream')
  async resume(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Res() res: Response,
  ): Promise<void> {
    await this.replies.findOwnReply(user.id, id);
    await this.replies.resume(id, new SseStream(res));
  }

  @Post('messages/:id/stop')
  @HttpCode(HttpStatus.OK)
  stop(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
  ): Promise<ChatMessageView> {
    return this.replies.stop(user.id, id);
  }

  @Post('messages/:id/retry')
  async retry(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id') id: string,
    @Res() res: Response,
  ): Promise<void> {
    const reply = await this.replies.retry(user.id, id);
    await this.replies.streamRetry(reply, new SseStream(res));
  }
}
