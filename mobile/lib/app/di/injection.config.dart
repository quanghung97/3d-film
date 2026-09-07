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

import '../../core/auth/i_social_auth_service.dart' as _i791;
import '../../core/auth/social_auth_module.dart' as _i90;
import '../../core/bloc/auth/auth_bloc.dart' as _i138;
import '../../core/iap/i_iap_service.dart' as _i525;
import '../../core/iap/iap_module.dart' as _i40;
import '../../core/notifications/push_notification_service.dart' as _i393;
import '../../core/storage/secure_store.dart' as _i571;
import '../../data/auth/apis/auth_api.dart' as _i555;
import '../../data/auth/datasources/local_auth_session_store.dart' as _i541;
import '../../data/auth/repositories/auth_repository_impl.dart' as _i388;
import '../../domain/auth/i_auth_repository.dart' as _i367;
import '../../presentation/login/bloc/login_bloc/login_bloc.dart' as _i507;
import '../../presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart'
    as _i402;
import '../../presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart'
    as _i912;
import 'network_module.dart' as _i567;
import 'vendor_module.dart' as _i320;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    final vendorModule = _$VendorModule();
    final socialAuthModule = _$SocialAuthModule();
    final iapModule = _$IapModule();
    gh.factory<_i402.OnboardingBloc>(() => _i402.OnboardingBloc());
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => networkModule.secureStorage,
    );
    gh.lazySingleton<_i892.FirebaseMessaging>(
      () => vendorModule.firebaseMessaging,
    );
    gh.lazySingleton<_i791.ISocialAuthService>(
      () => socialAuthModule.socialAuthService(),
    );
    gh.lazySingleton<_i525.IIapService>(() => iapModule.iapService());
    gh.lazySingleton<_i393.PushNotificationService>(
      () => _i393.PushNotificationService(gh<_i892.FirebaseMessaging>()),
    );
    gh.lazySingleton<_i571.SecureStore>(
      () => _i571.FlutterSecureStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i541.LocalAuthSessionStore>(
      () => _i541.LocalAuthSessionStore(gh<_i571.SecureStore>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.mainDio(gh<_i571.SecureStore>()),
      instanceName: 'dio.main',
    );
    gh.factory<_i555.AuthApi>(
      () => _i555.AuthApi(gh<_i361.Dio>(instanceName: 'dio.main')),
    );
    gh.factory<_i912.PaywallBloc>(
      () => _i912.PaywallBloc(gh<_i525.IIapService>()),
    );
    gh.lazySingleton<_i367.IAuthRepository>(
      () => _i388.AuthRepositoryImpl(gh<_i555.AuthApi>()),
    );
    gh.lazySingleton<_i138.AuthBloc>(
      () => _i138.AuthBloc(
        gh<_i367.IAuthRepository>(),
        gh<_i541.LocalAuthSessionStore>(),
        gh<_i571.SecureStore>(),
      ),
    );
    gh.factory<_i507.LoginBloc>(
      () => _i507.LoginBloc(
        gh<_i791.ISocialAuthService>(),
        gh<_i367.IAuthRepository>(),
        gh<_i541.LocalAuthSessionStore>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i567.NetworkModule {}

class _$VendorModule extends _i320.VendorModule {}

class _$SocialAuthModule extends _i90.SocialAuthModule {}

class _$IapModule extends _i40.IapModule {}
