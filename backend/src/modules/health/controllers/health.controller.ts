import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { SkipApiEnvelope } from '@common/decorators';

@ApiTags('Health')
@Controller('health')
export class HealthController {
  @Get()
  @SkipApiEnvelope()
  @ApiOperation({ summary: 'Liveness probe' })
  @ApiResponse({ status: 200, description: 'Service is up' })
  check(): { status: string } {
    return { status: 'ok' };
  }
}
