import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';

import { userSchema } from '@/modules/users/entities/user.entity';
import {
  askConversationSchema,
  askMessageSchema,
  askReportSchema,
  askStreamEventSchema,
} from './entities';
import { AskController } from './controllers/ask.controller';
import { AskService } from './services/ask.service';
import { AskStreamService } from './services/ask-stream.service';

/** HTTP/API wiring for durable Ask conversations. Worker and scheduler wiring
 * remain in their dedicated process modules. */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      askConversationSchema,
      askMessageSchema,
      askReportSchema,
      askStreamEventSchema,
      userSchema,
    ]),
    SecurityModule,
  ],
  providers: [AskService, AskStreamService],
  controllers: [AskController],
  exports: [AskService, AskStreamService],
})
export class AskModule {}
