import { Module } from '@nestjs/common';
import { McpModule } from '../mcp/mcp.module.js';
import { ConfigService } from '@nestjs/config';
import { ChatRecovery } from './chat-recovery.js';
import { ConversationsController } from './conversations.controller.js';
import { ConversationsService } from './conversations.service.js';
import { ReplyService } from './reply.service.js';
import { TestChatController } from './test-chat.controller.js';
import { TestChatService } from './test-chat.service.js';
import { ChatUsageService } from './chat-usage.service.js';
import { ChatModel } from './model/chat-model.js';
import { ClaudeChatModel } from './model/claude-chat.model.js';
import { FakeChatModel } from './model/fake-chat.model.js';
import { ReplyHub } from './reply-hub.js';

/** Spec 006: chat con los agentes y conversación de prueba del admin (plan §5). */
@Module({
  // Spec 007: el chat es cliente del MCP interno.
  imports: [McpModule],
  controllers: [ConversationsController, TestChatController],
  providers: [
    ReplyHub,
    ConversationsService,
    ReplyService,
    TestChatService,
    ChatUsageService,
    ChatRecovery,
    {
      provide: ChatModel,
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        config.get<string>('AI_PROVIDER') === 'fake'
          ? new FakeChatModel()
          : new ClaudeChatModel(config),
    },
  ],
  exports: [ChatUsageService, ReplyHub],
})
export class ChatModule {}
