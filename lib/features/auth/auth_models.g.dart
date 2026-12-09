// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionDevice _$SessionDeviceFromJson(Map<String, dynamic> json) =>
    _SessionDevice(
      deviceId: json['deviceId'] as String,
      platform: json['platform'] as String?,
      deviceBrand: json['deviceBrand'] as String?,
      deviceModel: json['deviceModel'] as String?,
      osVersion: json['osVersion'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      lastSeenAt: json['lastSeenAt'] as String?,
    );

Map<String, dynamic> _$SessionDeviceToJson(_SessionDevice instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'platform': instance.platform,
      'deviceBrand': instance.deviceBrand,
      'deviceModel': instance.deviceModel,
      'osVersion': instance.osVersion,
      'city': instance.city,
      'country': instance.country,
      'lastSeenAt': instance.lastSeenAt,
    };

_DeviceLimit _$DeviceLimitFromJson(Map<String, dynamic> json) => _DeviceLimit(
  maxDevices: (json['maxDevices'] as num?)?.toInt() ?? 1,
  devices:
      (json['devices'] as List<dynamic>?)
          ?.map((e) => SessionDevice.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SessionDevice>[],
);

Map<String, dynamic> _$DeviceLimitToJson(_DeviceLimit instance) =>
    <String, dynamic>{
      'maxDevices': instance.maxDevices,
      'devices': instance.devices,
    };

_PendingVerification _$PendingVerificationFromJson(Map<String, dynamic> json) =>
    _PendingVerification(
      email: json['email'] as String,
      resendAfterSeconds: (json['resendAfterSeconds'] as num?)?.toInt() ?? 120,
      devCode: json['devCode'] as String?,
    );

Map<String, dynamic> _$PendingVerificationToJson(
  _PendingVerification instance,
) => <String, dynamic>{
  'email': instance.email,
  'resendAfterSeconds': instance.resendAfterSeconds,
  'devCode': instance.devCode,
};
