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
import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { PratyantardashaDto } from '../dto';
import type { PratyantardashaResult } from '../interfaces';
import {
  VedicRestClient,
  VedicRestError,
} from '../services/vedic-rest-client.service';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicDashaController {
  constructor(private readonly vedic: VedicRestClient) {}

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
    @Body() dto: PratyantardashaDto,
  ): Promise<PratyantardashaResult> {
    try {
      return await this.vedic.computePratyantardasha(dto);
    } catch (error) {
      if (!(error instanceof VedicRestError)) throw error;
      if (error.status === 400) throw new AppException('VAL-001', 400);
      if (error.status === 429) throw new AppException('QUOTA-001', 429);
      // The partner key is server-owned, so upstream auth failures are gateway errors.
      throw new AppException('SRV-001', error.status === 504 ? 504 : 502);
    }
  }
}
