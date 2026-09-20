// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_device_token_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$RegisterDeviceTokenRequestToJson(
  _RegisterDeviceTokenRequest instance,
) => <String, dynamic>{
  'token': instance.token,
  'platform': _$DevicePlatformEnumMap[instance.platform]!,
};

const _$DevicePlatformEnumMap = {
  DevicePlatform.ios: 'ios',
  DevicePlatform.android: 'android',
};
