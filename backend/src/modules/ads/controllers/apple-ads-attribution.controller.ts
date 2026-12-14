import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { seconds, Throttle } from '@nestjs/throttler';
import { CurrentUserId } from '@common/decorators/current-user.decorator';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { AppleAttributionDto } from '../dto';
import { AppleAdsAttributionService } from '../services/apple-ads-attribution.service';

@ApiTags('Ads')
@ApiBearerAuth()
@Controller('ads')
@UseGuards(JwtAuthGuard)
export class AppleAdsAttributionController {
  constructor(private readonly attribution: AppleAdsAttributionService) {}

  @Post('apple-attribution')
  @HttpCode(HttpStatus.NO_CONTENT)
  @Throttle({ default: { limit: 10, ttl: seconds(60) } })
  @ApiResponse({
    status: 204,
    description: 'Attribution recorded or already present',
  })
  @ApiResponse({ status: 400, description: 'Invalid input or Apple token' })
  @ApiResponse({ status: 401, description: 'Missing or invalid session' })
  @ApiResponse({
    status: 429,
    description: 'Attribution request limit exceeded',
  })
  @ApiResponse({ status: 503, description: 'Apple attribution not available' })
  record(@CurrentUserId() userId: string, @Body() dto: AppleAttributionDto) {
    return this.attribution.record(
      userId,
      dto.installationId,
      dto.attributionToken,
    );
  }
}
