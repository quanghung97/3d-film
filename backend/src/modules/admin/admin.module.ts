import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { workerFailedJobSchema } from '@common/sqs/entities';
import { FailedJobsController } from './jobs/failed-jobs.controller';

@Module({
  imports: [MikroOrmModule.forFeature([workerFailedJobSchema])],
  controllers: [FailedJobsController],
})
export class AdminModule {}
