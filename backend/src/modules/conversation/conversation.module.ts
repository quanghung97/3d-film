import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';

import { userSchema } from '@/modules/users/entities/user.entity';
import {
  conversationSchema,
  messageSchema,
  messageReportSchema,
  streamEventSchema,
} from './entities';
import { ConversationController } from './controllers/conversation.controller';
import { ConversationService } from './services/conversation.service';
import { ConversationStreamService } from './services/conversation-stream.service';

/** HTTP/API wiring for durable conversations. Worker and scheduler wiring
 * remain in their dedicated process modules. */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      conversationSchema,
      messageSchema,
      messageReportSchema,
      streamEventSchema,
      userSchema,
    ]),
    SecurityModule,
  ],
  providers: [ConversationService, ConversationStreamService],
  controllers: [ConversationController],
  exports: [ConversationService, ConversationStreamService],
})
export class ConversationModule {}
