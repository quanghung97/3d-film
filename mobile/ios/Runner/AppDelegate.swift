import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Route incoming notifications through the notification centre so the
    // firebase_messaging plugin sees them. Without a delegate, iOS never
    // hands a tapped notification back to the app and onMessageOpenedApp /
    // getInitialMessage stay silent.
    UNUserNotificationCenter.current().delegate = self

    // Register for APNs. FCM cannot mint a device token on iOS until the APNs
    // token exists, so skipping this leaves the device unreachable.
    application.registerForRemoteNotifications()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
