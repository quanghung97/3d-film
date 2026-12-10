import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/auth/store_social_auth_service.dart';

/// Provides the active [ISocialAuthService] singleton.
@module
abstract class SocialAuthModule {
  @lazySingleton
  ISocialAuthService socialAuthService(AdsConsentService adsConsent) =>
      StoreSocialAuthService(adsConsent: adsConsent);
}
