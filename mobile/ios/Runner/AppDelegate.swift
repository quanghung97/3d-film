import AdServices
import Flutter
import FirebaseAnalytics
import FirebaseCore
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Firebase persists collection settings across app launches. Start closed.
    Analytics.setAnalyticsCollectionEnabled(false)
    if FirebaseApp.app() == nil { FirebaseApp.configure() }
    UserDefaults.standard.set(false, forKey: "FacebookAdvertiserIDCollectionEnabled")
    UserDefaults.standard.set(false, forKey: "FacebookAutoLogAppEventsEnabled")
    UserDefaults.standard.set(false, forKey: "FacebookSKAdNetworkReportEnabled")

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
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AstaraAppleAds") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "com.geniport.astara/apple_ads",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "attributionToken" else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .utility).async {
        let token = try? AAAttribution.attributionToken()
        DispatchQueue.main.async { result(token) }
      }
    }
  }
}
