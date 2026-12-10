package com.geniport.astara.tiktokads;

import android.content.Context;
import com.tiktok.TikTokBusinessSdk;
import com.tiktok.appevents.base.TTBaseEvent;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.Map;
import org.json.JSONObject;

public final class TikTokAdsPlugin implements FlutterPlugin {
    private MethodChannel channel;
    private boolean trackingEnabled;
    private static boolean stoppedForProcess;
    private static String externalId;

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        Context context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "com.geniport.astara/tiktok_ads");
        channel.setMethodCallHandler((call, result) -> handle(context, call, result));
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }

    private void handle(Context context, MethodCall call, MethodChannel.Result result) {
        switch (call.method) {
            case "initialize":
                if (!TikTokBusinessSdk.isInitialized()) {
                    String appId = call.argument("appId");
                    String token = call.argument("sdkToken");
                    TikTokBusinessSdk.initializeSdk(new TikTokBusinessSdk.TTConfig(context, token)
                            .setAppId(context.getPackageName())
                            .setTTAppId(appId)
                            .disableAutoStart()
                            .disableAutoIapTrack()
                            .disableRetentionLogging()
                            .disableAutoEnhancedDataPostbackEvent());
                }
                break;
            case "setTrackingEnabled":
                if (Boolean.TRUE.equals(call.arguments)) {
                    trackingEnabled = !stoppedForProcess;
                    if (trackingEnabled) {
                        TikTokBusinessSdk.startTrack();
                    }
                } else {
                    trackingEnabled = false;
                    // startTrack() only opens the network, not the SDK's global
                    // switch. Keep it off until the next process and consent check.
                    stoppedForProcess = true;
                    TikTokBusinessSdk.setSdkGlobalSwitch(false);
                    TikTokBusinessSdk.clearAll();
                }
                result.success(trackingEnabled);
                return;
            case "track":
                if (trackingEnabled) {
                    Map<String, Object> properties = call.argument("properties");
                    TikTokBusinessSdk.trackTTEvent(new TTBaseEvent(
                            call.argument("name"),
                            new JSONObject(properties),
                            call.argument("eventId")));
                }
                break;
            case "identify":
                String next = (String) call.arguments;
                if (externalId != null) {
                    TikTokBusinessSdk.logout();
                    externalId = null;
                }
                if (trackingEnabled && next != null) {
                    TikTokBusinessSdk.identify(next, null, null, null);
                    externalId = next;
                }
                break;
            default:
                result.notImplemented();
                return;
        }
        result.success(null);
    }
}
