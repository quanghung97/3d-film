import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean } from 'class-validator';

/**
 * PATCH /journal/ai-optin — REQ-JOUR-003.
 *
 * Carries the desired state explicitly rather than flipping whatever the
 * server currently holds: a blind toggle desynchronises as soon as two devices
 * (or one retried request) act on a stale view, and consent is exactly the
 * flag that must never end up the opposite of what the user chose.
 */
export class SetAiOptinDto {
  @ApiProperty({
    example: true,
    description: 'Whether The Priest may read journal entries for context',
  })
  @IsBoolean()
  enabled!: boolean;
}
