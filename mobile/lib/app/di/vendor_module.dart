import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';

/// Provides vendor SDK singletons. Repositories/services inject these via
/// constructor; never call `.instance` directly in feature code.
@module
abstract class VendorModule {
  @lazySingleton
  FirebaseMessaging get firebaseMessaging => FirebaseMessaging.instance;
}
