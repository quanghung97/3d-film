import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { workerFailedJobSchema } from '@common/sqs/entities';

@Module({
  imports: [MikroOrmModule.forFeature([workerFailedJobSchema])],
  // FailedJobsController is intentionally not registered: there is no admin
  // management/guard in place yet, so its endpoints must stay unexposed.
  // Re-add it to `controllers` once admin auth exists.
  controllers: [],
})
export class AdminModule {}
