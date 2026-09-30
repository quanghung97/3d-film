import { Injectable } from '@nestjs/common';

/** Terminal SQS failures remain in the DLQ for operator review and manual retry. */
@Injectable()
export class SqsDlqWorkerTask {}
