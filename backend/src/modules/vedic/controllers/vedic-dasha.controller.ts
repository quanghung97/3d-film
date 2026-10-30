import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { CurrentUserId } from '@common/decorators';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { PratyantardashaDto } from '../dto';
import type { PratyantardashaResult } from '../interfaces';
import { VedicDashaService } from '../services/vedic-dasha.service';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicDashaController {
  constructor(private readonly dasha: VedicDashaService) {}

  @Post('pratyantardasha')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Get nine sub minor periods within an Antardasha from the saved chart',
  })
  @ApiResponse({
    status: 200,
    description: 'Pratyantardasha periods; dates use YYYY-MM-DD',
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid planet, dates, or window',
  })
  @ApiResponse({
    status: 429,
    description: 'QUOTA-001 — partner rate limit exceeded',
  })
  @ApiResponse({
    status: 502,
    description: 'SRV-001 — core-vedic request failed',
  })
  async computePratyantardasha(
    @CurrentUserId() userId: string,
    @Body() dto: PratyantardashaDto,
  ): Promise<PratyantardashaResult> {
    return this.dasha.computePratyantardasha(userId, dto);
  }
}
