// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_claim_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoreClaimRequest _$StoreClaimRequestFromJson(Map<String, dynamic> json) =>
    StoreClaimRequest(
      provider: $enumDecode(_$StorePaymentProviderEnumMap, json['provider']),
      receiptData: json['receiptData'] as String,
      productRef: $enumDecodeNullable(
        _$StoreProductIdEnumMap,
        json['productRef'],
      ),
    );

Map<String, dynamic> _$StoreClaimRequestToJson(StoreClaimRequest instance) =>
    <String, dynamic>{
      'provider': _$StorePaymentProviderEnumMap[instance.provider]!,
      'productRef': ?_$StoreProductIdEnumMap[instance.productRef],
      'receiptData': instance.receiptData,
    };

const _$StorePaymentProviderEnumMap = {
  StorePaymentProvider.apple: 'apple',
  StorePaymentProvider.google: 'google',
};

const _$StoreProductIdEnumMap = {
  StoreProductId.monthly: 'com.geniport.lifelight.monthly',
  StoreProductId.annual: 'com.geniport.lifelight.annual',
};
