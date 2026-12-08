// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SessionDevice {

 String get deviceId; String? get platform; String? get deviceBrand; String? get deviceModel; String? get osVersion; String? get city; String? get country; String? get lastSeenAt;
/// Create a copy of SessionDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionDeviceCopyWith<SessionDevice> get copyWith => _$SessionDeviceCopyWithImpl<SessionDevice>(this as SessionDevice, _$identity);

  /// Serializes this SessionDevice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SessionDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionDevice&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.deviceBrand, _this.deviceBrand) || other.deviceBrand == _this.deviceBrand)&&(identical(other.deviceModel, _this.deviceModel) || other.deviceModel == _this.deviceModel)&&(identical(other.osVersion, _this.osVersion) || other.osVersion == _this.osVersion)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SessionDevice;
  return Object.hash(runtimeType,_this.deviceId,_this.platform,_this.deviceBrand,_this.deviceModel,_this.osVersion,_this.city,_this.country,_this.lastSeenAt);
}

@override
String toString() {
  final _this = this as SessionDevice;
  return 'SessionDevice(deviceId: ${_this.deviceId}, platform: ${_this.platform}, deviceBrand: ${_this.deviceBrand}, deviceModel: ${_this.deviceModel}, osVersion: ${_this.osVersion}, city: ${_this.city}, country: ${_this.country}, lastSeenAt: ${_this.lastSeenAt})';
}


}

/// @nodoc
abstract mixin class $SessionDeviceCopyWith<$Res>  {
  factory $SessionDeviceCopyWith(SessionDevice value, $Res Function(SessionDevice) _then) = _$SessionDeviceCopyWithImpl;
@useResult
$Res call({
 String deviceId, String? platform, String? deviceBrand, String? deviceModel, String? osVersion, String? city, String? country, String? lastSeenAt
});




}
/// @nodoc
class _$SessionDeviceCopyWithImpl<$Res>
    implements $SessionDeviceCopyWith<$Res> {
  _$SessionDeviceCopyWithImpl(this._self, this._then);

  final SessionDevice _self;
  final $Res Function(SessionDevice) _then;

/// Create a copy of SessionDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? platform = freezed,Object? deviceBrand = freezed,Object? deviceModel = freezed,Object? osVersion = freezed,Object? city = freezed,Object? country = freezed,Object? lastSeenAt = freezed,}) {
  return _then(SessionDevice(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,deviceBrand: freezed == deviceBrand ? _self.deviceBrand : deviceBrand // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,osVersion: freezed == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionDevice].
extension SessionDevicePatterns on SessionDevice {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionDevice() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionDevice value)  $default,){
final _that = this;
switch (_that) {
case _SessionDevice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionDevice value)?  $default,){
final _that = this;
switch (_that) {
case _SessionDevice() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  String? platform,  String? deviceBrand,  String? deviceModel,  String? osVersion,  String? city,  String? country,  String? lastSeenAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionDevice() when $default != null:
return $default(_that.deviceId,_that.platform,_that.deviceBrand,_that.deviceModel,_that.osVersion,_that.city,_that.country,_that.lastSeenAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  String? platform,  String? deviceBrand,  String? deviceModel,  String? osVersion,  String? city,  String? country,  String? lastSeenAt)  $default,) {final _that = this;
switch (_that) {
case _SessionDevice():
return $default(_that.deviceId,_that.platform,_that.deviceBrand,_that.deviceModel,_that.osVersion,_that.city,_that.country,_that.lastSeenAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  String? platform,  String? deviceBrand,  String? deviceModel,  String? osVersion,  String? city,  String? country,  String? lastSeenAt)?  $default,) {final _that = this;
switch (_that) {
case _SessionDevice() when $default != null:
return $default(_that.deviceId,_that.platform,_that.deviceBrand,_that.deviceModel,_that.osVersion,_that.city,_that.country,_that.lastSeenAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionDevice implements SessionDevice {
  const _SessionDevice({required this.deviceId, this.platform, this.deviceBrand, this.deviceModel, this.osVersion, this.city, this.country, this.lastSeenAt});
  factory _SessionDevice.fromJson(Map<String, dynamic> json) => _$SessionDeviceFromJson(json);

@override final  String deviceId;
@override final  String? platform;
@override final  String? deviceBrand;
@override final  String? deviceModel;
@override final  String? osVersion;
@override final  String? city;
@override final  String? country;
@override final  String? lastSeenAt;

/// Create a copy of SessionDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionDeviceCopyWith<_SessionDevice> get copyWith => __$SessionDeviceCopyWithImpl<_SessionDevice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionDeviceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionDevice&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.deviceBrand, deviceBrand) || other.deviceBrand == deviceBrand)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.osVersion, osVersion) || other.osVersion == osVersion)&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,platform,deviceBrand,deviceModel,osVersion,city,country,lastSeenAt);
}

@override
String toString() {
    return 'SessionDevice(deviceId: $deviceId, platform: $platform, deviceBrand: $deviceBrand, deviceModel: $deviceModel, osVersion: $osVersion, city: $city, country: $country, lastSeenAt: $lastSeenAt)';
}


}

/// @nodoc
abstract mixin class _$SessionDeviceCopyWith<$Res> implements $SessionDeviceCopyWith<$Res> {
  factory _$SessionDeviceCopyWith(_SessionDevice value, $Res Function(_SessionDevice) _then) = __$SessionDeviceCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, String? platform, String? deviceBrand, String? deviceModel, String? osVersion, String? city, String? country, String? lastSeenAt
});




}
/// @nodoc
class __$SessionDeviceCopyWithImpl<$Res>
    implements _$SessionDeviceCopyWith<$Res> {
  __$SessionDeviceCopyWithImpl(this._self, this._then);

  final _SessionDevice _self;
  final $Res Function(_SessionDevice) _then;

/// Create a copy of SessionDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? platform = freezed,Object? deviceBrand = freezed,Object? deviceModel = freezed,Object? osVersion = freezed,Object? city = freezed,Object? country = freezed,Object? lastSeenAt = freezed,}) {
  return _then(_SessionDevice(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,deviceBrand: freezed == deviceBrand ? _self.deviceBrand : deviceBrand // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,osVersion: freezed == osVersion ? _self.osVersion : osVersion // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DeviceLimit {

 int get maxDevices; List<SessionDevice> get devices;
/// Create a copy of DeviceLimit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceLimitCopyWith<DeviceLimit> get copyWith => _$DeviceLimitCopyWithImpl<DeviceLimit>(this as DeviceLimit, _$identity);

  /// Serializes this DeviceLimit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceLimit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceLimit&&(identical(other.maxDevices, _this.maxDevices) || other.maxDevices == _this.maxDevices)&&const DeepCollectionEquality().equals(other.devices, _this.devices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceLimit;
  return Object.hash(runtimeType,_this.maxDevices,const DeepCollectionEquality().hash(_this.devices));
}

@override
String toString() {
  final _this = this as DeviceLimit;
  return 'DeviceLimit(maxDevices: ${_this.maxDevices}, devices: ${_this.devices})';
}


}

/// @nodoc
abstract mixin class $DeviceLimitCopyWith<$Res>  {
  factory $DeviceLimitCopyWith(DeviceLimit value, $Res Function(DeviceLimit) _then) = _$DeviceLimitCopyWithImpl;
@useResult
$Res call({
 int maxDevices, List<SessionDevice> devices
});




}
/// @nodoc
class _$DeviceLimitCopyWithImpl<$Res>
    implements $DeviceLimitCopyWith<$Res> {
  _$DeviceLimitCopyWithImpl(this._self, this._then);

  final DeviceLimit _self;
  final $Res Function(DeviceLimit) _then;

/// Create a copy of DeviceLimit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxDevices = null,Object? devices = null,}) {
  return _then(DeviceLimit(
maxDevices: null == maxDevices ? _self.maxDevices : maxDevices // ignore: cast_nullable_to_non_nullable
as int,devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as List<SessionDevice>,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceLimit].
extension DeviceLimitPatterns on DeviceLimit {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceLimit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceLimit() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceLimit value)  $default,){
final _that = this;
switch (_that) {
case _DeviceLimit():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceLimit value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceLimit() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxDevices,  List<SessionDevice> devices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceLimit() when $default != null:
return $default(_that.maxDevices,_that.devices);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxDevices,  List<SessionDevice> devices)  $default,) {final _that = this;
switch (_that) {
case _DeviceLimit():
return $default(_that.maxDevices,_that.devices);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxDevices,  List<SessionDevice> devices)?  $default,) {final _that = this;
switch (_that) {
case _DeviceLimit() when $default != null:
return $default(_that.maxDevices,_that.devices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceLimit implements DeviceLimit {
  const _DeviceLimit({this.maxDevices = 1,  List<SessionDevice> devices = const <SessionDevice>[]}): _devices = devices;
  factory _DeviceLimit.fromJson(Map<String, dynamic> json) => _$DeviceLimitFromJson(json);

@override@JsonKey() final  int maxDevices;
 final  List<SessionDevice> _devices;
@override@JsonKey() List<SessionDevice> get devices {
  if (_devices is EqualUnmodifiableListView) return _devices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_devices);
}


/// Create a copy of DeviceLimit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceLimitCopyWith<_DeviceLimit> get copyWith => __$DeviceLimitCopyWithImpl<_DeviceLimit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceLimitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceLimit&&(identical(other.maxDevices, maxDevices) || other.maxDevices == maxDevices)&&const DeepCollectionEquality().equals(other.devices, _devices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maxDevices,const DeepCollectionEquality().hash(_devices));
}

@override
String toString() {
    return 'DeviceLimit(maxDevices: $maxDevices, devices: $devices)';
}


}

/// @nodoc
abstract mixin class _$DeviceLimitCopyWith<$Res> implements $DeviceLimitCopyWith<$Res> {
  factory _$DeviceLimitCopyWith(_DeviceLimit value, $Res Function(_DeviceLimit) _then) = __$DeviceLimitCopyWithImpl;
@override @useResult
$Res call({
 int maxDevices, List<SessionDevice> devices
});




}
/// @nodoc
class __$DeviceLimitCopyWithImpl<$Res>
    implements _$DeviceLimitCopyWith<$Res> {
  __$DeviceLimitCopyWithImpl(this._self, this._then);

  final _DeviceLimit _self;
  final $Res Function(_DeviceLimit) _then;

/// Create a copy of DeviceLimit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxDevices = null,Object? devices = null,}) {
  return _then(_DeviceLimit(
maxDevices: null == maxDevices ? _self.maxDevices : maxDevices // ignore: cast_nullable_to_non_nullable
as int,devices: null == devices ? _self._devices : devices // ignore: cast_nullable_to_non_nullable
as List<SessionDevice>,
  ));
}


}


/// @nodoc
mixin _$PendingVerification {

 String get email; int get resendAfterSeconds; String? get devCode;
/// Create a copy of PendingVerification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingVerificationCopyWith<PendingVerification> get copyWith => _$PendingVerificationCopyWithImpl<PendingVerification>(this as PendingVerification, _$identity);

  /// Serializes this PendingVerification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PendingVerification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingVerification&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.resendAfterSeconds, _this.resendAfterSeconds) || other.resendAfterSeconds == _this.resendAfterSeconds)&&(identical(other.devCode, _this.devCode) || other.devCode == _this.devCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PendingVerification;
  return Object.hash(runtimeType,_this.email,_this.resendAfterSeconds,_this.devCode);
}

@override
String toString() {
  final _this = this as PendingVerification;
  return 'PendingVerification(email: ${_this.email}, resendAfterSeconds: ${_this.resendAfterSeconds}, devCode: ${_this.devCode})';
}


}

/// @nodoc
abstract mixin class $PendingVerificationCopyWith<$Res>  {
  factory $PendingVerificationCopyWith(PendingVerification value, $Res Function(PendingVerification) _then) = _$PendingVerificationCopyWithImpl;
@useResult
$Res call({
 String email, int resendAfterSeconds, String? devCode
});




}
/// @nodoc
class _$PendingVerificationCopyWithImpl<$Res>
    implements $PendingVerificationCopyWith<$Res> {
  _$PendingVerificationCopyWithImpl(this._self, this._then);

  final PendingVerification _self;
  final $Res Function(PendingVerification) _then;

/// Create a copy of PendingVerification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? resendAfterSeconds = null,Object? devCode = freezed,}) {
  return _then(PendingVerification(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,resendAfterSeconds: null == resendAfterSeconds ? _self.resendAfterSeconds : resendAfterSeconds // ignore: cast_nullable_to_non_nullable
as int,devCode: freezed == devCode ? _self.devCode : devCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingVerification].
extension PendingVerificationPatterns on PendingVerification {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingVerification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingVerification() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingVerification value)  $default,){
final _that = this;
switch (_that) {
case _PendingVerification():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingVerification value)?  $default,){
final _that = this;
switch (_that) {
case _PendingVerification() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  int resendAfterSeconds,  String? devCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingVerification() when $default != null:
return $default(_that.email,_that.resendAfterSeconds,_that.devCode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  int resendAfterSeconds,  String? devCode)  $default,) {final _that = this;
switch (_that) {
case _PendingVerification():
return $default(_that.email,_that.resendAfterSeconds,_that.devCode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  int resendAfterSeconds,  String? devCode)?  $default,) {final _that = this;
switch (_that) {
case _PendingVerification() when $default != null:
return $default(_that.email,_that.resendAfterSeconds,_that.devCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingVerification implements PendingVerification {
  const _PendingVerification({required this.email, this.resendAfterSeconds = 120, this.devCode});
  factory _PendingVerification.fromJson(Map<String, dynamic> json) => _$PendingVerificationFromJson(json);

@override final  String email;
@override@JsonKey() final  int resendAfterSeconds;
@override final  String? devCode;

/// Create a copy of PendingVerification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingVerificationCopyWith<_PendingVerification> get copyWith => __$PendingVerificationCopyWithImpl<_PendingVerification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingVerificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingVerification&&(identical(other.email, email) || other.email == email)&&(identical(other.resendAfterSeconds, resendAfterSeconds) || other.resendAfterSeconds == resendAfterSeconds)&&(identical(other.devCode, devCode) || other.devCode == devCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,email,resendAfterSeconds,devCode);
}

@override
String toString() {
    return 'PendingVerification(email: $email, resendAfterSeconds: $resendAfterSeconds, devCode: $devCode)';
}


}

/// @nodoc
abstract mixin class _$PendingVerificationCopyWith<$Res> implements $PendingVerificationCopyWith<$Res> {
  factory _$PendingVerificationCopyWith(_PendingVerification value, $Res Function(_PendingVerification) _then) = __$PendingVerificationCopyWithImpl;
@override @useResult
$Res call({
 String email, int resendAfterSeconds, String? devCode
});




}
/// @nodoc
class __$PendingVerificationCopyWithImpl<$Res>
    implements _$PendingVerificationCopyWith<$Res> {
  __$PendingVerificationCopyWithImpl(this._self, this._then);

  final _PendingVerification _self;
  final $Res Function(_PendingVerification) _then;

/// Create a copy of PendingVerification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? resendAfterSeconds = null,Object? devCode = freezed,}) {
  return _then(_PendingVerification(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,resendAfterSeconds: null == resendAfterSeconds ? _self.resendAfterSeconds : resendAfterSeconds // ignore: cast_nullable_to_non_nullable
as int,devCode: freezed == devCode ? _self.devCode : devCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
