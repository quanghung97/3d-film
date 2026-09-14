import 'package:injectable/injectable.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/iap/in_app_purchase_service.dart';

/// Provides the active [IIapService] singleton.
@module
abstract class IapModule {
  @lazySingleton
  IIapService iapService() => InAppPurchaseService();
}
