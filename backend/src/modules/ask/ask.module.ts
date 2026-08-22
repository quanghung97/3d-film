import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';

import { askSessionSchema } from './entities/ask-session.entity';
import { askTurnSchema } from './entities/ask-turn.entity';
import { askReportSchema } from './entities/ask-report.entity';
import { AskService } from './services/ask.service';
import { AskController } from './controllers/ask.controller';

/**
 * F06 "Ask the Vedas" feature module (API process only).
 *
 * `ask-daily` quota (QuotaService) and the `ask-reply` dispatcher (JobDispatcher)
 * are both provided by @Global modules, so no extra imports are required. The
 * reply job itself lives in the worker process (JobModule), not here.
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      askSessionSchema,
      askTurnSchema,
      askReportSchema,
    ]),
    SecurityModule,
  ],
  providers: [AskService],
  controllers: [AskController],
  exports: [AskService],
})
export class AskModule {}
