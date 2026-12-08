import { ChatRecovery } from '../src/chat/chat-recovery.js';
import { ChatUsageService } from '../src/chat/chat-usage.service.js';
import { seedAgent } from './catalog-helpers.js';
import {
  createTestApp,
  resetDatabase,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** RN-6.4 y ADR-0008, contra Postgres real. Los endpoints se prueban en chat*.e2e-spec.ts. */
describe('Chat: límite diario y recuperación (e2e)', () => {
  let ctx: TestContext;
  let usage: ChatUsageService;
  let consumerId: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    usage = ctx.app.get(ChatUsageService);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    await tokenFor(ctx, validConsumer);
    consumerId = (
      await ctx.prisma.user.findUniqueOrThrow({
        where: { email: validConsumer.email },
      })
    ).id;
  });

  it('reserva hasta el límite (50) y luego devuelve null', async () => {
    await ctx.prisma.$executeRaw`
      INSERT INTO chat_usage ("userId", day, count)
      VALUES (${consumerId}, (now() AT TIME ZONE 'America/Guatemala')::date, 48)`;
    expect(await usage.reserve(consumerId)).not.toBeNull();
    expect(await usage.reserve(consumerId)).not.toBeNull();
    expect(await usage.reserve(consumerId)).toBeNull();
    expect(await usage.usedToday(consumerId)).toBe(50);
  });

  it('sin carreras: 10 reservas a la vez con 3 libres → exactamente 3', async () => {
    await ctx.prisma.$executeRaw`
      INSERT INTO chat_usage ("userId", day, count)
      VALUES (${consumerId}, (now() AT TIME ZONE 'America/Guatemala')::date, 47)`;
    const results = await Promise.all(
      Array.from({ length: 10 }, () => usage.reserve(consumerId)),
    );
    expect(results.filter(Boolean)).toHaveLength(3);
    expect(await usage.usedToday(consumerId)).toBe(50);
  });

  it('liberar devuelve el mensaje del mismo día', async () => {
    const reservation = await usage.reserve(consumerId);
    expect(reservation?.day).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(await usage.usedToday(consumerId)).toBe(1);
    await usage.release(reservation!);
    expect(await usage.usedToday(consumerId)).toBe(0);
    await usage.release(reservation!);
    expect(await usage.usedToday(consumerId)).toBe(0);
  });

  it('el uso de otro día no cuenta para hoy', async () => {
    await ctx.prisma.$executeRaw`
      INSERT INTO chat_usage ("userId", day, count)
      VALUES (${consumerId}, (now() AT TIME ZONE 'America/Guatemala')::date - 1, 50)`;
    expect(await usage.reserve(consumerId)).not.toBeNull();
  });

  it('al arrancar, las respuestas que quedaron en curso pasan a fallidas', async () => {
    await tokenFor(ctx, validAdmin);
    const agentId = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
    });
    const conversation = await ctx.prisma.conversation.create({
      data: { consumerId, agentId },
    });
    const user = await ctx.prisma.chatMessage.create({
      data: { conversationId: conversation.id, role: 'USER', text: 'hola' },
    });
    const reply = await ctx.prisma.chatMessage.create({
      data: {
        conversationId: conversation.id,
        role: 'ASSISTANT',
        text: 'a medias',
        status: 'STREAMING',
        replyToId: user.id,
      },
    });

    await ctx.app.get(ChatRecovery).onApplicationBootstrap();

    const after = await ctx.prisma.chatMessage.findUniqueOrThrow({
      where: { id: reply.id },
    });
    expect(after).toMatchObject({
      status: 'FAILED',
      failureCode: 'AI_INTERRUPTED',
      text: '',
    });
  });
});
