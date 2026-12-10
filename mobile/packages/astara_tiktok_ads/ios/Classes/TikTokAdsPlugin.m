#import "TikTokAdsPlugin.h"
#import <TikTokBusinessSDK/TikTokBusiness.h>

static NSString *externalId;

@implementation TikTokAdsPlugin {
    BOOL _trackingEnabled;
}

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
    FlutterMethodChannel *channel = [FlutterMethodChannel
        methodChannelWithName:@"com.geniport.astara/tiktok_ads"
              binaryMessenger:registrar.messenger];
    [registrar addMethodCallDelegate:[[self alloc] init] channel:channel];
}

- (void)handleMethodCall:(FlutterMethodCall *)call result:(FlutterResult)result {
    if ([call.method isEqualToString:@"initialize"]) {
        if ([TikTokBusiness isInitialized]) {
            result(nil);
            return;
        }
        NSDictionary *args = call.arguments;
        TikTokConfig *config = [TikTokConfig configWithAccessToken:args[@"sdkToken"]
                                                          appId:args[@"appStoreId"]
                                                    tiktokAppId:args[@"appId"]];
        if (!config) {
            result([FlutterError errorWithCode:@"INVALID_CONFIG" message:nil details:nil]);
            return;
        }
        [config disablePaymentTracking];
        [config disableRetentionTracking];
        [config disableAutoEnhancedDataPostbackEvent];
        [TikTokBusiness initializeSdk:config completionHandler:^(BOOL success, NSError *error) {
            result(success ? nil : [FlutterError errorWithCode:@"SDK_INIT_FAILED" message:nil details:nil]);
        }];
        return;
    } else if ([call.method isEqualToString:@"setTrackingEnabled"]) {
        _trackingEnabled = [call.arguments boolValue];
        [TikTokBusiness setTrackingEnabled:_trackingEnabled];
        result(@(_trackingEnabled));
        return;
    } else if ([call.method isEqualToString:@"track"]) {
        if (_trackingEnabled) {
            NSDictionary *args = call.arguments;
            TikTokBaseEvent *event = [[TikTokBaseEvent alloc] initWithEventName:args[@"name"]
                                                                   properties:args[@"properties"]
                                                                      eventId:args[@"eventId"]];
            [TikTokBusiness trackTTEvent:event];
        }
    } else if ([call.method isEqualToString:@"identify"]) {
        if (externalId) {
            [TikTokBusiness logout];
            externalId = nil;
        }
        if (_trackingEnabled && [call.arguments isKindOfClass:[NSString class]]) {
            externalId = [call.arguments copy];
            [TikTokBusiness identifyWithExternalID:externalId externalUserName:nil phoneNumber:nil email:nil];
        }
    } else {
        result(FlutterMethodNotImplemented);
        return;
    }
    result(nil);
}
@end
