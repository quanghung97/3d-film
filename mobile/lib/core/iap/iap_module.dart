import 'package:injectable/injectable.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/iap/mock_iap_service.dart';

/// Provides the active [IIapService] singleton.
///
/// TODO(replace-store-ids): swap [MockIapService] for a real
/// `in_app_purchase`-backed implementation here once store products exist —
/// this is the single place that needs to change.
@module
abstract class IapModule {
  @lazySingleton
  IIapService iapService() => MockIapService();
}
