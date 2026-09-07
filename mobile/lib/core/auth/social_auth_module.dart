import 'package:injectable/injectable.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/auth/store_social_auth_service.dart';

/// Provides the active [ISocialAuthService] singleton.
@module
abstract class SocialAuthModule {
  @lazySingleton
  ISocialAuthService socialAuthService() => StoreSocialAuthService();
}
