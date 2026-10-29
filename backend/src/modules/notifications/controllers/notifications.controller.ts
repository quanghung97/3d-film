import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  NotImplementedException,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiExcludeEndpoint,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { I18nLang } from 'nestjs-i18n';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import {
  CurrentUser,
  CurrentUserId,
} from '@common/decorators/current-user.decorator';
import { PaginationQueryDto, PaginatedResponseDto } from '@common/dto';
import { DeviceTokenService } from '../services/device-token.service';
import { NotificationService } from '../services/notification.service';
import { NotificationPreferenceService } from '../services/notification-preference.service';
import {
  NotificationDto,
  NotificationIdParamDto,
  NotificationBadgeDto,
  NotificationPreferencesDto,
  RegisterDeviceTokenDto,
  UnregisterDeviceTokenDto,
  UpdateNotificationPreferencesDto,
} from '../dto';

@ApiTags('Notifications')
@ApiBearerAuth()
@Controller('notifications')
@UseGuards(JwtAuthGuard)
export class NotificationsController {
  constructor(
    private readonly deviceTokenService: DeviceTokenService,
    private readonly notificationService: NotificationService,
    private readonly notificationPreferenceService: NotificationPreferenceService,
  ) {}

  @Get('preferences')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Get account-level push notification preferences' })
  @ApiResponse({ status: 200, description: 'Push notification preferences' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getPreferences(
    @CurrentUserId() userId: string,
  ): Promise<NotificationPreferencesDto> {
    return this.notificationPreferenceService.get(userId);
  }

  @Patch('preferences')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Update account-level push notification preferences',
  })
  @ApiResponse({ status: 200, description: 'Push notification preferences' })
  @ApiResponse({ status: 400, description: 'Invalid request body' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  updatePreferences(
    @CurrentUserId() userId: string,
    @Body() dto: UpdateNotificationPreferencesDto,
  ): Promise<NotificationPreferencesDto> {
    return this.notificationPreferenceService.update(userId, dto);
  }

  @Post('device-tokens')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Register a device token for push notifications' })
  @ApiResponse({ status: 201, description: 'Device token registered' })
  @ApiResponse({ status: 400, description: 'Invalid request body' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async registerDeviceToken(
    @CurrentUserId() userId: string,
    @Body() dto: RegisterDeviceTokenDto,
  ): Promise<void> {
    await this.deviceTokenService.register(userId, dto.token, dto.platform);
  }

  @Delete('device-tokens')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Unregister a device token' })
  @ApiResponse({ status: 200, description: 'Device token removed' })
  @ApiResponse({ status: 400, description: 'Invalid request body' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async unregisterDeviceToken(
    @CurrentUserId() userId: string,
    @Body() dto: UnregisterDeviceTokenDto,
  ): Promise<void> {
    await this.deviceTokenService.unregister(userId, dto.token);
  }

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Get in-app notification feed (SENT only, newest first)',
  })
  @ApiResponse({ status: 200, description: 'Paginated notification feed' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  listFeed(
    @CurrentUser() user: { userId: string; language?: string },
    @Query() query: PaginationQueryDto,
    @I18nLang() language?: string,
  ): Promise<PaginatedResponseDto<NotificationDto>> {
    // The feed is localized at read time, so the caller's language travels with
    // the query rather than being frozen into the row at send time.
    return this.notificationService.listFeed(
      user.userId,
      query,
      user.language ?? language,
    );
  }

  @Get('badge')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Get the current unread notification badge count' })
  @ApiResponse({ status: 200, description: 'Unread notification count' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  badge(@CurrentUserId() userId: string): Promise<NotificationBadgeDto> {
    return this.notificationService.getUnreadCount(userId);
  }

  @Get(':id')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Get one sent notification and its routing action' })
  @ApiResponse({
    status: 200,
    description: 'Localized notification, without marking it read',
  })
  @ApiResponse({ status: 400, description: 'Invalid notification identifier' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 404,
    description: 'Notification not found or not owned by user',
  })
  getById(
    @CurrentUser() user: { userId: string; language?: string },
    @Param() params: NotificationIdParamDto,
    @I18nLang() language?: string,
  ): Promise<NotificationDto> {
    return this.notificationService.getById(
      user.userId,
      params.id,
      user.language ?? language,
    );
  }

  @Patch(':id/read')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Mark a notification as read' })
  @ApiResponse({ status: 200, description: 'Notification marked as read' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 404,
    description: 'Notification not found or not owned by user',
  })
  async markRead(
    @CurrentUserId() userId: string,
    @Param('id') id: string,
  ): Promise<void> {
    await this.notificationService.markRead(userId, id);
  }

  // TODO(admin): expose via AdminGuard when admin roles exist. Internal callers use NotificationService.sendToUser() directly.
  @Post('send')
  @ApiExcludeEndpoint()
  async sendNotification(): Promise<never> {
    throw new NotImplementedException();
  }
}
