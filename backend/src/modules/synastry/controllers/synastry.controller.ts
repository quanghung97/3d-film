import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';
import { PaginationQueryDto, PaginatedResponseDto } from '@common/dto';

import { SynastryService } from '../services/synastry.service';
import {
  CreateProfileDto,
  CreateTurnDto,
  SynastryProfileDto,
  SynastryTurnDto,
  SynastryTurnIdParamDto,
  SynastryWalletDto,
} from '../dto';
import { SynastryWalletService } from '../services/synastry-wallet.service';

/**
 * F11 "Vedic Partner" routes (owner-only, JWT-protected).
 *
 *   POST   /synastry                → 202, spend a pooled turn + queue reply
 *   POST   /synastry/profiles      → 201, save a partner profile (no edit/delete)
 *   GET    /synastry/profiles      → list saved partner profiles
 *   GET    /synastry               → list your turns (answer hidden until opened)
 *   POST   /synastry/:id/open      → reveal a sealed answer (paid = full, free = teaser)
 */
@ApiTags('Synastry')
@ApiBearerAuth()
@Controller('synastry')
@UseGuards(JwtAuthGuard)
export class SynastryController {
  constructor(
    private readonly synastry: SynastryService,
    private readonly wallet: SynastryWalletService,
  ) {}

  @Post()
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({
    summary: 'Spend a pooled turn and queue a compatibility reply',
  })
  @ApiResponse({ status: 202, description: 'accepted — turn queued for reply' })
  @ApiResponse({
    status: 401,
    description: 'AUTH-001 / AUTH-003 — invalid JWT / content locked',
  })
  @ApiResponse({ status: 402, description: 'QUOTA-001 — turn pool exhausted' })
  @ApiResponse({ status: 404, description: 'profile not found / not owned' })
  async sendTurn(
    @CurrentUserId() userId: string,
    @Body() dto: CreateTurnDto,
  ): Promise<SynastryTurnDto> {
    return this.synastry.sendTurn(userId, dto);
  }

  @Post('profiles')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Save a partner profile (no edit/delete)' })
  @ApiResponse({ status: 201, description: 'partner profile created' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — saved-profile cap reached',
  })
  async createProfile(
    @CurrentUserId() userId: string,
    @Body() dto: CreateProfileDto,
  ): Promise<SynastryProfileDto> {
    return this.synastry.createProfile(userId, dto);
  }

  @Get('profiles')
  @ApiOperation({ summary: 'List your saved partner profiles' })
  @ApiResponse({ status: 200, description: 'list of partner profiles' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getProfiles(
    @CurrentUserId() userId: string,
  ): Promise<SynastryProfileDto[]> {
    return this.synastry.getProfiles(userId);
  }

  @Get()
  @ApiOperation({
    summary: 'List your synastry turns (answer hidden until opened)',
  })
  @ApiResponse({ status: 200, description: 'paginated list of synastry turns' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getTurns(
    @CurrentUserId() userId: string,
    @Query() query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<SynastryTurnDto>> {
    return this.synastry.getTurns(userId, query);
  }

  @Get('wallet')
  @ApiOperation({ summary: 'Current synastry wallet pool state' })
  @ApiResponse({ status: 200, description: 'wallet pool state' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getWallet(@CurrentUserId() userId: string): Promise<SynastryWalletDto> {
    return SynastryWalletDto.fromEntity(await this.wallet.ensureWallet(userId));
  }

  @Post(':id/open')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reveal a sealed answer (paid = full, free = teaser)',
  })
  @ApiResponse({ status: 200, description: 'answer revealed' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async openTurn(
    @CurrentUserId() userId: string,
    @Param() { id }: SynastryTurnIdParamDto,
  ): Promise<SynastryTurnDto> {
    return this.synastry.openTurn(userId, id);
  }
}
