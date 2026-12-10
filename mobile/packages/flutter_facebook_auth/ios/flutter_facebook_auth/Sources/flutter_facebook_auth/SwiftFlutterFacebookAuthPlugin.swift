import Flutter
import UIKit

import FBSDKCoreKit


@objc(FlutterFacebookAuthPlugin)
public class SwiftFlutterFacebookAuthPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
    private var facebookAuth: FacebookAuth?
    private var hasHandledMethod = false
    public static func register(with registrar: FlutterPluginRegistrar) {
        // Registration must not initialize Meta before the app consent gate.
        let channel = FlutterMethodChannel(name: "app.meedu/flutter_facebook_auth", binaryMessenger: registrar.messenger())
        let instance = SwiftFlutterFacebookAuthPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        registrar.addApplicationDelegate(instance)
        registrar.addSceneDelegate(instance)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // The app prepares the SDK before invoking login. Non-login queries
        // must not initialize it incidentally during plugin registration.
        if facebookAuth == nil {
            ApplicationDelegate.shared.initializeSDK()
            facebookAuth = FacebookAuth()
        }
        hasHandledMethod = true
        facebookAuth?.handle(call, result: result)
    }



    /// START ALLOW HANDLE NATIVE FACEBOOK APP
    public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [AnyHashable : Any] = [:]) -> Bool {
        // App Events initialization is deferred by the application.
        return true
    }

    public func application( _ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:] ) -> Bool {
        guard hasHandledMethod else { return false }
        let processed = ApplicationDelegate.shared.application(
            app, open: url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation])
        return processed;
    }

    // Scene lifecycle equivalent of `application(_:open:options:)`. iOS 13+
    // routes URL openings (including the native Facebook app callback via the
    // fb<APP_ID>:// scheme) here when UIApplicationSceneManifest is enabled.
    public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
        guard hasHandledMethod else { return false }
        return URLContexts.contains { context in
            guard context.url.scheme?.hasPrefix("fb") == true else { return false }

            return ApplicationDelegate.shared.application(
                UIApplication.shared,
                open: context.url,
                sourceApplication: context.options.sourceApplication,
                annotation: context.options.annotation
            )
        }
    }
    /// END ALLOW HANDLE NATIVE FACEBOOK APP
}
