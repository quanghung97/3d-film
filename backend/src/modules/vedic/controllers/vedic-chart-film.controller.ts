import {
  Body,
  Controller,
  Header,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
  HttpException,
  NotFoundException,
  PreconditionFailedException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { status } from '@grpc/grpc-js';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUserId } from '@common/decorators';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { ChartFilmDto } from '../dto/chart-film.dto';
import { VedicChartFilmClient } from '../services/vedic-chart-film-client.service';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic/chart-film')
@UseGuards(JwtAuthGuard)
export class VedicChartFilmController {
  constructor(
    private readonly film: VedicChartFilmClient,
    private readonly identity: CustomerChartResolverService,
  ) {}

  @Post()
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'private, no-store')
  @ApiOperation({
    summary: 'Start or read the current personalized Vedic chart film',
  })
  async requestFilm(
    @CurrentUserId() userId: string,
    @Body() dto: ChartFilmDto,
  ) {
    const chart = await this.identity.getVerifiedChartRef(userId);
    try {
      return await this.film.requestFilm({ ...dto, ...chart });
    } catch (error) {
      const code = (error as { code?: number })?.code;
      if (code === status.NOT_FOUND)
        throw new NotFoundException('Chart unavailable');
      if (code === status.FAILED_PRECONDITION)
        throw new PreconditionFailedException('Chart film unavailable');
      if (code === status.RESOURCE_EXHAUSTED)
        throw new HttpException('Chart film request limit reached', 429);
      throw new ServiceUnavailableException('Chart film service unavailable');
    }
  }
}
