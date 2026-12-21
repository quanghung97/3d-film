// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:firebase_messaging/firebase_messaging.dart' as _i892;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:isar_community/isar.dart' as _i214;

import '../../core/analytics/ads_consent_service.dart' as _i80;
import '../../core/analytics/ads_conversion_reporter.dart' as _i15;
import '../../core/analytics/apple_ads_attribution.dart' as _i628;
import '../../core/analytics/event_tracking_manager.dart' as _i419;
import '../../core/analytics/firebase_analytics_service.dart' as _i630;
import '../../core/analytics/i_analytics_service.dart' as _i644;
import '../../core/analytics/tiktok_ads_events.dart' as _i1062;
import '../../core/auth/i_social_auth_service.dart' as _i791;
import '../../core/auth/social_auth_module.dart' as _i90;
import '../../core/bloc/app_language/app_language_bloc.dart' as _i313;
import '../../core/bloc/auth/auth_bloc.dart' as _i138;
import '../../core/bloc/user_profile/user_profile_bloc.dart' as _i778;
import '../../core/i18n/app_language_manager.dart' as _i741;
import '../../core/iap/i_iap_service.dart' as _i525;
import '../../core/iap/iap_module.dart' as _i41;
import '../../core/identifiers/client_message_id_generator.dart' as _i396;
import '../../core/network/journal_lease_interceptor.dart' as _i442;
import '../../core/notifications/push_notification_service.dart' as _i393;
import '../../core/services/device_timezone_service.dart' as _i287;
import '../../core/storage/installation_id.dart' as _i191;
import '../../core/storage/secure_store.dart' as _i571;
import '../../data/ads/apis/apple_attribution_api.dart' as _i317;
import '../../data/astrology/apis/life_map_basic_info_api.dart' as _i97;
import '../../data/astrology/apis/life_map_chart_api.dart' as _i1053;
import '../../data/astrology/datasources/life_map_chart_isar_data_source.dart'
    as _i194;
import '../../data/astrology/repositories/life_map_basic_info_repository_impl.dart'
    as _i55;
import '../../data/astrology/repositories/life_map_chart_repository_impl.dart'
    as _i338;
import '../../data/auth/apis/auth_api.dart' as _i555;
import '../../data/auth/auth_session_coordinator.dart' as _i86;
import '../../data/auth/datasources/local_auth_session_store.dart' as _i541;
import '../../data/auth/repositories/auth_repository_impl.dart' as _i388;
import '../../data/calendar/apis/calendar_api.dart' as _i533;
import '../../data/calendar/repositories/calendar_repository_impl.dart'
    as _i1047;
import '../../data/conversation/apis/conversation_api.dart' as _i669;
import '../../data/conversation/datasources/conversation_stream_data_source.dart'
    as _i809;
import '../../data/conversation/repositories/conversation_repository_impl.dart'
    as _i111;
import '../../data/film/apis/film_upcoming_api.dart' as _i493;
import '../../data/film/film_repository.dart' as _i382;
import '../../data/film/film_sky_repository.dart' as _i1019;
import '../../data/film/film_upcoming_repository.dart' as _i1005;
import '../../data/interpretation/apis/interpretation_api.dart' as _i816;
import '../../data/interpretation/datasources/interpretation_stream_data_source.dart'
    as _i732;
import '../../data/interpretation/repositories/interpretation_repository_impl.dart'
    as _i61;
import '../../data/journal/apis/journal_api.dart' as _i478;
import '../../data/journal/repositories/journal_repository_impl.dart' as _i100;
import '../../data/location/geolocator_location_adapter.dart' as _i1065;
import '../../data/location/location_adapter.dart' as _i844;
import '../../data/location/location_manager.dart' as _i570;
import '../../data/notification/apis/notification_api.dart' as _i810;
import '../../data/notification/repositories/notification_repository_impl.dart'
    as _i110;
import '../../data/onboarding/apis/birth_place_api.dart' as _i779;
import '../../data/onboarding/apis/onboarding_api.dart' as _i435;
import '../../data/onboarding/repositories/birth_place_repository_impl.dart'
    as _i1003;
import '../../data/onboarding/repositories/first_glimpse_repository_impl.dart'
    as _i276;
import '../../data/onboarding/repositories/onboarding_repository_impl.dart'
    as _i733;
import '../../data/payment/apis/payment_api.dart' as _i538;
import '../../data/payment/repositories/payment_repository_impl.dart' as _i583;
import '../../data/rectification/apis/rectification_api.dart' as _i1002;
import '../../data/rectification/datasources/rectification_stream_data_source.dart'
    as _i437;
import '../../data/rectification/repositories/rectification_repository_impl.dart'
    as _i363;
import '../../data/synastry/apis/synastry_api.dart' as _i988;
import '../../data/synastry/datasources/synastry_stream_data_source.dart'
    as _i756;
import '../../data/synastry/repositories/synastry_repository_impl.dart'
    as _i873;
import '../../data/transit/apis/transit_api.dart' as _i404;
import '../../data/transit/repositories/transit_repository_impl.dart' as _i263;
import '../../data/user/apis/user_api.dart' as _i802;
import '../../data/user/repositories/interpretation_preferences_repository_impl.dart'
    as _i156;
import '../../data/user/repositories/user_repository_iml.dart' as _i677;
import '../../domain/astrology/i_life_map_basic_info_repository.dart' as _i940;
import '../../domain/astrology/i_life_map_chart_cache.dart' as _i1056;
import '../../domain/astrology/i_life_map_chart_repository.dart' as _i1040;
import '../../domain/auth/i_auth_repository.dart' as _i367;
import '../../domain/calendar/i_calendar_repository.dart' as _i422;
import '../../domain/conversation/i_conversation_cache.dart' as _i355;
import '../../domain/conversation/i_conversation_repository.dart' as _i130;
import '../../domain/film/i_film_playback_cache.dart' as _i474;
import '../../domain/film/i_film_repository.dart' as _i926;
import '../../domain/film/i_film_sky_repository.dart' as _i107;
import '../../domain/film/i_film_upcoming_repository.dart' as _i504;
import '../../domain/interpretation/i_interpretation_repository.dart' as _i261;
import '../../domain/journal/i_journal_repository.dart' as _i794;
import '../../domain/location/i_location_manager.dart' as _i443;
import '../../domain/notification/i_notification_permission_manager.dart'
    as _i163;
import '../../domain/notification/i_notification_repository.dart' as _i886;
import '../../domain/onboarding/entities/onboarding_options.dart' as _i734;
import '../../domain/onboarding/i_birth_place_repository.dart' as _i668;
import '../../domain/onboarding/i_first_glimpse_repository.dart' as _i796;
import '../../domain/onboarding/i_onboarding_repository.dart' as _i746;
import '../../domain/payment/i_payment_repository.dart' as _i46;
import '../../domain/rectification/i_rectification_repository.dart' as _i605;
import '../../domain/synastry/i_synastry_repository.dart' as _i63;
import '../../domain/transit/i_transit_repository.dart' as _i8;
import '../../domain/transit/i_upcoming_transit_cache.dart' as _i682;
import '../../domain/user/i_interpretation_preferences_repository.dart'
    as _i242;
import '../../domain/user/i_user_repository.dart' as _i553;
import '../../presentation/login/bloc/login_bloc/login_bloc.dart' as _i507;
import '../../presentation/nav_calendar/cubit/calendar_month_cubit.dart' as _i6;
import '../../presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart'
    as _i701;
import '../../presentation/nav_chart/cubit/life_map_basic_info_cubit.dart'
    as _i277;
import '../../presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart'
    as _i699;
import '../../presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart'
    as _i252;
import '../../presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart'
    as _i1046;
import '../../presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart'
    as _i40;
import '../../presentation/nav_home/cubit/home_upcoming_transits_cubit.dart'
    as _i815;
import '../../presentation/nav_journal/bloc/journal_gate_bloc.dart' as _i237;
import '../../presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart'
    as _i95;
import '../../presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart'
    as _i118;
import '../../presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart'
    as _i1038;
import '../../presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart'
    as _i989;
import '../../presentation/notification/bloc/notification_list_bloc.dart'
    as _i454;
import '../../presentation/notification/cubit/notification_badge_cubit.dart'
    as _i201;
import '../../presentation/notification/cubit/notification_status_cubit.dart'
    as _i265;
import '../../presentation/notification/notification_navigation_service.dart'
    as _i162;
import '../../presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart'
    as _i742;
import '../../presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart'
    as _i402;
import '../../presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart'
    as _i912;
import '../../presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart'
    as _i234;
import '../../presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart'
    as _i621;
import '../../presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart'
    as _i108;
import '../../presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart'
    as _i1021;
import '../../presentation/synastry/bloc/synastry_letters_bloc.dart' as _i171;
import '../../presentation/synastry/bloc/synastry_reading_flow_bloc.dart'
    as _i919;
import '../../presentation/synastry/bloc/synastry_workflow_bloc.dart' as _i817;
import 'conversation_cache_module.dart' as _i659;
import 'film_playback_cache_module.dart' as _i548;
import 'network_module.dart' as _i567;
import 'notification_permission_module.dart' as _i736;
import 'upcoming_transit_cache_module.dart' as _i798;
import 'vendor_module.dart' as _i320;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    final conversationCacheModule = _$ConversationCacheModule();
    final vendorModule = _$VendorModule();
    final iapModule = _$IapModule();
    final filmPlaybackCacheModule = _$FilmPlaybackCacheModule();
    final upcomingTransitCacheModule = _$UpcomingTransitCacheModule();
    final socialAuthModule = _$SocialAuthModule();
    final notificationPermissionModule = _$NotificationPermissionModule();
    gh.factory<bool>(() => networkModule.debugDiagnosticsEnabled);
    gh.factory<_i108.RectificationScreeningBloc>(
      () => _i108.RectificationScreeningBloc(),
    );
    await gh.lazySingletonAsync<_i214.Isar>(
      () => conversationCacheModule.conversationIsar(),
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => networkModule.secureStorage,
    );
    gh.lazySingleton<_i442.JournalLeaseStore>(
      () => networkModule.journalLeaseStore,
    );
    gh.lazySingleton<_i892.FirebaseMessaging>(
      () => vendorModule.firebaseMessaging,
    );
    gh.lazySingleton<_i741.AppLanguageManager>(
      () => _i741.AppLanguageManager(),
    );
    gh.lazySingleton<_i525.IIapService>(() => iapModule.iapService());
    gh.lazySingleton<_i287.DeviceTimezoneService>(
      () => _i287.DeviceTimezoneService(),
    );
    gh.lazySingleton<_i571.SecureStore>(
      () => _i571.FlutterSecureStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i396.IClientMessageIdGenerator>(
      () => const _i396.UuidClientMessageIdGenerator(),
    );
    gh.lazySingleton<_i844.LocationPlatformAdapter>(
      () => _i1065.GeolocatorLocationAdapter(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.photonDio,
      instanceName: 'dio.photon',
    );
    gh.lazySingleton<_i80.AdsConsentService>(
      () => _i80.AdsConsentService(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i313.AppLanguageBloc>(
      () => _i313.AppLanguageBloc(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i191.InstallationId>(
      () => _i191.InstallationId(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i443.ILocationManager>(
      () => _i570.LocationManager(
        gh<_i844.LocationPlatformAdapter>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.lazySingleton<_i474.IFilmPlaybackCache>(
      () => filmPlaybackCacheModule.filmPlaybackCache(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i682.IUpcomingTransitCache>(
      () => upcomingTransitCacheModule.upcomingTransitCache(
        gh<_i571.SecureStore>(),
      ),
    );
    gh.lazySingleton<_i644.IAnalyticsService>(
      () => _i630.FirebaseAnalyticsService(
        gh<_i571.SecureStore>(),
        consent: gh<_i80.AdsConsentService>(),
        conversions: gh<_i15.AdsConversionReporter>(),
      ),
    );
    gh.lazySingleton<_i541.LocalAuthSessionStore>(
      () => _i541.LocalAuthSessionStore(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i419.EventTrackingManager>(
      () => _i419.EventTrackingManager(gh<_i644.IAnalyticsService>()),
    );
    gh.lazySingleton<_i194.LifeMapChartIsarDataSource>(
      () => conversationCacheModule.lifeMapChartDataSource(
        gh<_i214.Isar>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.lazySingleton<_i355.IConversationCache>(
      () => conversationCacheModule.conversationCache(
        gh<_i214.Isar>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.factory<_i779.BirthPlaceApi>(
      () => _i779.BirthPlaceApi(gh<_i361.Dio>(instanceName: 'dio.photon')),
    );
    gh.lazySingleton<_i1062.TikTokAdsEvents>(
      () => _i1062.TikTokAdsEvents(gh<_i80.AdsConsentService>()),
    );
    gh.lazySingleton<_i791.ISocialAuthService>(
      () => socialAuthModule.socialAuthService(gh<_i80.AdsConsentService>()),
    );
    gh.lazySingleton<_i86.AuthSessionCoordinator>(
      () => _i86.AuthSessionCoordinator(gh<_i541.LocalAuthSessionStore>()),
    );
    gh.lazySingleton<_i1056.ILifeMapChartCache>(
      () => conversationCacheModule.lifeMapChartCache(
        gh<_i194.LifeMapChartIsarDataSource>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.mainDio(
        gh<_i541.LocalAuthSessionStore>(),
        gh<_i741.AppLanguageManager>(),
        gh<_i442.JournalLeaseStore>(),
      ),
      instanceName: 'dio.main',
    );
    gh.lazySingleton<_i668.IBirthPlaceRepository>(
      () => _i1003.BirthPlaceRepositoryImpl(gh<_i779.BirthPlaceApi>()),
    );
    gh.factory<_i742.AddressSearchBloc>(
      () => _i742.AddressSearchBloc(gh<_i668.IBirthPlaceRepository>()),
    );
    gh.lazySingleton<_i15.AdsConversionReporter>(
      () => _i15.AdsConversionReporter(
        gh<_i80.AdsConsentService>(),
        gh<_i1062.TikTokAdsEvents>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.lazySingleton<_i107.IFilmSkyRepository>(
      () => _i1019.FilmSkyRepository(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.lazySingleton<_i926.IFilmRepository>(
      () => _i382.FilmRepository(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i809.ConversationStreamDataSource>(
      () => _i809.ConversationStreamDataSource(
        gh<_i361.Dio>(instanceName: 'dio.main'),
      ),
    );
    gh.factory<_i732.InterpretationStreamDataSource>(
      () => _i732.InterpretationStreamDataSource(
        gh<_i361.Dio>(instanceName: 'dio.main'),
      ),
    );
    gh.factory<_i437.RectificationStreamDataSource>(
      () => _i437.RectificationStreamDataSource(
        gh<_i361.Dio>(instanceName: 'dio.main'),
      ),
    );
    gh.factory<_i756.SynastryStreamDataSource>(
      () => _i756.SynastryStreamDataSource(
        gh<_i361.Dio>(instanceName: 'dio.main'),
      ),
    );
    gh.factory<_i317.AppleAttributionApi>(
      () => _i317.AppleAttributionApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i97.LifeMapBasicInfoApi>(
      () => _i97.LifeMapBasicInfoApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i1053.LifeMapChartApi>(
      () => _i1053.LifeMapChartApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i555.AuthApi>(
      () => _i555.AuthApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i533.CalendarApi>(
      () => _i533.CalendarApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i669.ConversationApi>(
      () => _i669.ConversationApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i493.FilmUpcomingApi>(
      () => _i493.FilmUpcomingApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i816.InterpretationApi>(
      () => _i816.InterpretationApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i478.JournalApi>(
      () => _i478.JournalApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i810.NotificationApi>(
      () => _i810.NotificationApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i435.OnboardingApi>(
      () => _i435.OnboardingApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i538.PaymentApi>(
      () => _i538.PaymentApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i1002.RectificationApi>(
      () => _i1002.RectificationApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i988.SynastryApi>(
      () => _i988.SynastryApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i404.TransitApi>(
      () => _i404.TransitApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i802.UserApi>(
      () => _i802.UserApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.lazySingleton<_i46.IPaymentRepository>(
      () => _i583.PaymentRepositoryImpl(gh<_i538.PaymentApi>()),
    );
    gh.lazySingleton<_i796.IFirstGlimpseRepository>(
      () => _i276.FirstGlimpseRepositoryImpl(gh<_i435.OnboardingApi>()),
    );
    gh.lazySingleton<_i63.ISynastryRepository>(
      () => _i873.SynastryRepositoryImpl(
        gh<_i988.SynastryApi>(),
        gh<_i756.SynastryStreamDataSource>(),
        gh<_i541.LocalAuthSessionStore>(),
        gh<_i741.AppLanguageManager>(),
      ),
    );
    gh.lazySingleton<_i367.IAuthRepository>(
      () => _i388.AuthRepositoryImpl(
        gh<_i555.AuthApi>(),
        gh<_i86.AuthSessionCoordinator>(),
        gh<_i191.InstallationId>(),
      ),
    );
    gh.lazySingleton<_i746.IOnboardingRepository>(
      () => _i733.OnboardingRepositoryImpl(
        gh<_i435.OnboardingApi>(),
        gh<_i86.AuthSessionCoordinator>(),
      ),
    );
    gh.lazySingleton<_i8.ITransitRepository>(
      () => _i263.TransitRepositoryImpl(gh<_i404.TransitApi>()),
    );
    gh.lazySingleton<_i794.IJournalRepository>(
      () => _i100.JournalRepositoryImpl(
        gh<_i478.JournalApi>(),
        gh<_i442.JournalLeaseStore>(),
        eventTracking: gh<_i419.EventTrackingManager>(),
      ),
    );
    gh.lazySingleton<_i605.IRectificationRepository>(
      () => _i363.RectificationRepositoryImpl(
        gh<_i1002.RectificationApi>(),
        gh<_i437.RectificationStreamDataSource>(),
        gh<_i541.LocalAuthSessionStore>(),
      ),
    );
    gh.factory<_i507.LoginBloc>(
      () => _i507.LoginBloc(
        gh<_i791.ISocialAuthService>(),
        gh<_i367.IAuthRepository>(),
        gh<_i644.IAnalyticsService>(),
        deviceTimezoneService: gh<_i287.DeviceTimezoneService>(),
      ),
    );
    gh.factory<_i621.RectificationQaBloc>(
      () => _i621.RectificationQaBloc(
        gh<_i605.IRectificationRepository>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.factory<_i1021.RectificationSwapBloc>(
      () => _i1021.RectificationSwapBloc(
        gh<_i605.IRectificationRepository>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.factory<_i402.OnboardingBloc>(
      () => _i402.OnboardingBloc(
        gh<_i746.IOnboardingRepository>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.factory<_i234.RectificationEntryCubit>(
      () => _i234.RectificationEntryCubit(gh<_i605.IRectificationRepository>()),
    );
    gh.lazySingleton<_i422.ICalendarRepository>(
      () => _i1047.CalendarRepositoryImpl(
        gh<_i533.CalendarApi>(),
        gh<_i741.AppLanguageManager>(),
      ),
    );
    gh.lazySingleton<_i504.IFilmUpcomingRepository>(
      () => _i1005.FilmUpcomingRepository(gh<_i493.FilmUpcomingApi>()),
    );
    gh.lazySingleton<_i242.IInterpretationPreferencesRepository>(
      () => _i156.InterpretationPreferencesRepository(gh<_i802.UserApi>()),
    );
    gh.factory<_i815.HomeUpcomingTransitsCubit>(
      () => _i815.HomeUpcomingTransitsCubit(
        gh<_i8.ITransitRepository>(),
        gh<_i682.IUpcomingTransitCache>(),
      ),
    );
    gh.lazySingleton<_i261.IInterpretationRepository>(
      () => _i61.InterpretationRepositoryImpl(
        gh<_i816.InterpretationApi>(),
        gh<_i732.InterpretationStreamDataSource>(),
        gh<_i741.AppLanguageManager>(),
      ),
    );
    gh.lazySingleton<_i940.ILifeMapBasicInfoRepository>(
      () => _i55.LifeMapBasicInfoRepositoryImpl(gh<_i97.LifeMapBasicInfoApi>()),
    );
    gh.factory<_i277.LifeMapBasicInfoCubit>(
      () =>
          _i277.LifeMapBasicInfoCubit(gh<_i940.ILifeMapBasicInfoRepository>()),
    );
    gh.lazySingleton<_i553.IUserRepository>(
      () => _i677.UserRepositoryImpl(
        gh<_i802.UserApi>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.factory<_i989.InterpretationPreferencesBloc>(
      () => _i989.InterpretationPreferencesBloc(
        gh<_i242.IInterpretationPreferencesRepository>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.lazySingleton<_i130.IConversationRepository>(
      () => _i111.ConversationRepositoryImpl(
        gh<_i669.ConversationApi>(),
        gh<_i809.ConversationStreamDataSource>(),
      ),
    );
    gh.factory<_i171.SynastryLettersBloc>(
      () => _i171.SynastryLettersBloc(gh<_i63.ISynastryRepository>()),
    );
    gh.factory<_i919.SynastryReadingFlowBloc>(
      () => _i919.SynastryReadingFlowBloc(gh<_i63.ISynastryRepository>()),
    );
    gh.lazySingleton<_i886.INotificationRepository>(
      () => _i110.NotificationRepositoryImpl(gh<_i810.NotificationApi>()),
    );
    gh.factory<_i778.UserProfileBloc>(
      () => _i778.UserProfileBloc(gh<_i553.IUserRepository>()),
    );
    gh.factory<_i118.JournalListBloc>(
      () => _i118.JournalListBloc(gh<_i794.IJournalRepository>()),
    );
    gh.factory<_i1038.JournalChangePinBloc>(
      () => _i1038.JournalChangePinBloc(gh<_i794.IJournalRepository>()),
    );
    gh.lazySingleton<_i1040.ILifeMapChartRepository>(
      () => _i338.LifeMapChartRepositoryImpl(
        gh<_i1053.LifeMapChartApi>(),
        cache: gh<_i194.LifeMapChartIsarDataSource>(),
        sessionStore: gh<_i541.LocalAuthSessionStore>(),
        languageManager: gh<_i741.AppLanguageManager>(),
      ),
    );
    gh.lazySingleton<_i628.AppleAdsAttribution>(
      () => _i628.AppleAdsAttribution(
        gh<_i80.AdsConsentService>(),
        gh<_i541.LocalAuthSessionStore>(),
        gh<_i317.AppleAttributionApi>(),
      ),
    );
    gh.factory<_i95.JournalComposeBloc>(
      () => _i95.JournalComposeBloc(
        gh<_i794.IJournalRepository>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.factoryParam<_i252.ConversationListBloc, String, _i138.AuthBloc?>(
      (_ownerUserId, _authBloc) => _i252.ConversationListBloc(
        gh<_i130.IConversationRepository>(),
        gh<_i355.IConversationCache>(),
        _ownerUserId,
        _authBloc,
      ),
    );
    gh.factory<_i817.SynastryWorkflowBloc>(
      () => _i817.SynastryWorkflowBloc(
        gh<_i63.ISynastryRepository>(),
        pushNotificationService: gh<_i393.PushNotificationService>(),
        eventTracking: gh<_i419.EventTrackingManager>(),
      ),
    );
    gh.factory<_i912.PaywallBloc>(
      () => _i912.PaywallBloc(
        gh<_i525.IIapService>(),
        gh<_i46.IPaymentRepository>(),
        gh<_i644.IAnalyticsService>(),
        conversions: gh<_i15.AdsConversionReporter>(),
      ),
    );
    gh.factory<_i454.NotificationListBloc>(
      () => _i454.NotificationListBloc(gh<_i886.INotificationRepository>()),
    );
    gh.lazySingleton<_i393.PushNotificationService>(
      () => _i393.PushNotificationService(
        gh<_i892.FirebaseMessaging>(),
        gh<_i886.INotificationRepository>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i701.CalendarMuhurtaCubit>(
      () => _i701.CalendarMuhurtaCubit(
        gh<_i422.ICalendarRepository>(),
        gh<_i443.ILocationManager>(),
      ),
    );
    gh.factoryParam<
      _i1046.InterpretationDeepDiveBloc,
      _i734.InterpretationDomain,
      bool?
    >(
      (domain, streamingEnabled) => _i1046.InterpretationDeepDiveBloc(
        gh<_i261.IInterpretationRepository>(),
        domain,
        gh<_i644.IAnalyticsService>(),
        streamingEnabled: streamingEnabled,
      ),
    );
    gh.factory<_i6.CalendarMonthCubit>(
      () => _i6.CalendarMonthCubit(gh<_i422.ICalendarRepository>()),
    );
    gh.lazySingleton<_i138.AuthBloc>(
      () => _i138.AuthBloc(
        gh<_i367.IAuthRepository>(),
        gh<_i541.LocalAuthSessionStore>(),
        gh<_i553.IUserRepository>(),
        gh<_i46.IPaymentRepository>(),
        conversationCache: gh<_i355.IConversationCache>(),
        upcomingTransitCache: gh<_i682.IUpcomingTransitCache>(),
        lifeMapChartCache: gh<_i1056.ILifeMapChartCache>(),
        filmPlaybackCache: gh<_i474.IFilmPlaybackCache>(),
        socialAuthService: gh<_i791.ISocialAuthService>(),
        pushNotificationService: gh<_i393.PushNotificationService>(),
        deviceTimezoneService: gh<_i287.DeviceTimezoneService>(),
        eventTracking: gh<_i419.EventTrackingManager>(),
      ),
    );
    gh.factory<_i237.JournalGateBloc>(
      () => _i237.JournalGateBloc(
        gh<_i794.IJournalRepository>(),
        gh<_i791.ISocialAuthService>(),
        gh<_i138.AuthBloc>(),
        gh<_i644.IAnalyticsService>(),
      ),
    );
    gh.lazySingleton<_i162.NotificationNavigationService>(
      () => _i162.NotificationNavigationService(
        gh<_i886.INotificationRepository>(),
      ),
    );
    gh.factory<_i201.NotificationBadgeCubit>(
      () => _i201.NotificationBadgeCubit(gh<_i886.INotificationRepository>()),
    );
    gh.lazySingleton<_i163.INotificationPermissionManager>(
      () => notificationPermissionModule.notificationPermissionManager(
        gh<_i393.PushNotificationService>(),
      ),
    );
    gh.factoryParam<_i699.ConversationDetailBloc, String, _i138.AuthBloc?>(
      (_ownerUserId, _authBloc) => _i699.ConversationDetailBloc(
        gh<_i130.IConversationRepository>(),
        gh<_i355.IConversationCache>(),
        gh<_i443.ILocationManager>(),
        gh<_i741.AppLanguageManager>(),
        gh<_i396.IClientMessageIdGenerator>(),
        gh<_i419.EventTrackingManager>(),
        _ownerUserId,
        _authBloc,
      ),
    );
    gh.factory<_i40.LifeMapChartBloc>(
      () => _i40.LifeMapChartBloc(gh<_i1040.ILifeMapChartRepository>()),
    );
    gh.factory<_i265.NotificationStatusCubit>(
      () => _i265.NotificationStatusCubit(
        gh<_i163.INotificationPermissionManager>(),
        gh<_i886.INotificationRepository>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i567.NetworkModule {}

class _$ConversationCacheModule extends _i659.ConversationCacheModule {}

class _$VendorModule extends _i320.VendorModule {}

class _$IapModule extends _i41.IapModule {}

class _$FilmPlaybackCacheModule extends _i548.FilmPlaybackCacheModule {}

class _$UpcomingTransitCacheModule extends _i798.UpcomingTransitCacheModule {}

class _$SocialAuthModule extends _i90.SocialAuthModule {}

class _$NotificationPermissionModule
    extends _i736.NotificationPermissionModule {}
