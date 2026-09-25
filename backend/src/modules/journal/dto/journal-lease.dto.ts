import { ApiProperty } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';

/** Supplied only by the app after the PIN endpoint returned this opaque lease. */
export class JournalLeaseDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  leaseId!: string;
}
