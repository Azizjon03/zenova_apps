// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filter_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FilterModel {

@JsonKey(name: 'data') List<Data>? get data;
/// Create a copy of FilterModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterModelCopyWith<FilterModel> get copyWith => _$FilterModelCopyWithImpl<FilterModel>(this as FilterModel, _$identity);

  /// Serializes this FilterModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterModel&&const DeepCollectionEquality().equals(other.data, data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(data));

@override
String toString() {
  return 'FilterModel(data: $data)';
}


}

/// @nodoc
abstract mixin class $FilterModelCopyWith<$Res>  {
  factory $FilterModelCopyWith(FilterModel value, $Res Function(FilterModel) _then) = _$FilterModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'data') List<Data>? data
});




}
/// @nodoc
class _$FilterModelCopyWithImpl<$Res>
    implements $FilterModelCopyWith<$Res> {
  _$FilterModelCopyWithImpl(this._self, this._then);

  final FilterModel _self;
  final $Res Function(FilterModel) _then;

/// Create a copy of FilterModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(_self.copyWith(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<Data>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FilterModel].
extension FilterModelPatterns on FilterModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilterModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilterModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilterModel value)  $default,){
final _that = this;
switch (_that) {
case _FilterModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilterModel value)?  $default,){
final _that = this;
switch (_that) {
case _FilterModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'data')  List<Data>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilterModel() when $default != null:
return $default(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'data')  List<Data>? data)  $default,) {final _that = this;
switch (_that) {
case _FilterModel():
return $default(_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'data')  List<Data>? data)?  $default,) {final _that = this;
switch (_that) {
case _FilterModel() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FilterModel implements FilterModel {
  const _FilterModel({@JsonKey(name: 'data') final  List<Data>? data}): _data = data;
  factory _FilterModel.fromJson(Map<String, dynamic> json) => _$FilterModelFromJson(json);

 final  List<Data>? _data;
@override@JsonKey(name: 'data') List<Data>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of FilterModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilterModelCopyWith<_FilterModel> get copyWith => __$FilterModelCopyWithImpl<_FilterModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FilterModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilterModel&&const DeepCollectionEquality().equals(other._data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));

@override
String toString() {
  return 'FilterModel(data: $data)';
}


}

/// @nodoc
abstract mixin class _$FilterModelCopyWith<$Res> implements $FilterModelCopyWith<$Res> {
  factory _$FilterModelCopyWith(_FilterModel value, $Res Function(_FilterModel) _then) = __$FilterModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'data') List<Data>? data
});




}
/// @nodoc
class __$FilterModelCopyWithImpl<$Res>
    implements _$FilterModelCopyWith<$Res> {
  __$FilterModelCopyWithImpl(this._self, this._then);

  final _FilterModel _self;
  final $Res Function(_FilterModel) _then;

/// Create a copy of FilterModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_FilterModel(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<Data>?,
  ));
}


}


/// @nodoc
mixin _$Data {

@JsonKey(name: 'id') int? get id;@JsonKey(name: 'contract_id') int? get contract_id;@JsonKey(name: 'agent_id') int? get agent_id;@JsonKey(name: 'region_id') String? get region_id;@JsonKey(name: 'district_id') String? get district_id;@JsonKey(name: 'approved_by') int? get approved_by;@JsonKey(name: 'reason_by_agent') String? get reason_by_agent;@JsonKey(name: 'comment_by_agent') dynamic get comment_by_agent;@JsonKey(name: 'comment_by_approver') String? get comment_by_approver;@JsonKey(name: 'status') String? get status;@JsonKey(name: 'created_at') String? get created_at;@JsonKey(name: 'updated_at') String? get updated_at;@JsonKey(name: 'contract') Contract? get contract;@JsonKey(name: 'region') Region? get region;@JsonKey(name: 'district') District? get district;
/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataCopyWith<Data> get copyWith => _$DataCopyWithImpl<Data>(this as Data, _$identity);

  /// Serializes this Data to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Data&&(identical(other.id, id) || other.id == id)&&(identical(other.contract_id, contract_id) || other.contract_id == contract_id)&&(identical(other.agent_id, agent_id) || other.agent_id == agent_id)&&(identical(other.region_id, region_id) || other.region_id == region_id)&&(identical(other.district_id, district_id) || other.district_id == district_id)&&(identical(other.approved_by, approved_by) || other.approved_by == approved_by)&&(identical(other.reason_by_agent, reason_by_agent) || other.reason_by_agent == reason_by_agent)&&const DeepCollectionEquality().equals(other.comment_by_agent, comment_by_agent)&&(identical(other.comment_by_approver, comment_by_approver) || other.comment_by_approver == comment_by_approver)&&(identical(other.status, status) || other.status == status)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.contract, contract) || other.contract == contract)&&(identical(other.region, region) || other.region == region)&&(identical(other.district, district) || other.district == district));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contract_id,agent_id,region_id,district_id,approved_by,reason_by_agent,const DeepCollectionEquality().hash(comment_by_agent),comment_by_approver,status,created_at,updated_at,contract,region,district);

@override
String toString() {
  return 'Data(id: $id, contract_id: $contract_id, agent_id: $agent_id, region_id: $region_id, district_id: $district_id, approved_by: $approved_by, reason_by_agent: $reason_by_agent, comment_by_agent: $comment_by_agent, comment_by_approver: $comment_by_approver, status: $status, created_at: $created_at, updated_at: $updated_at, contract: $contract, region: $region, district: $district)';
}


}

/// @nodoc
abstract mixin class $DataCopyWith<$Res>  {
  factory $DataCopyWith(Data value, $Res Function(Data) _then) = _$DataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'contract_id') int? contract_id,@JsonKey(name: 'agent_id') int? agent_id,@JsonKey(name: 'region_id') String? region_id,@JsonKey(name: 'district_id') String? district_id,@JsonKey(name: 'approved_by') int? approved_by,@JsonKey(name: 'reason_by_agent') String? reason_by_agent,@JsonKey(name: 'comment_by_agent') dynamic comment_by_agent,@JsonKey(name: 'comment_by_approver') String? comment_by_approver,@JsonKey(name: 'status') String? status,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at,@JsonKey(name: 'contract') Contract? contract,@JsonKey(name: 'region') Region? region,@JsonKey(name: 'district') District? district
});


$ContractCopyWith<$Res>? get contract;$RegionCopyWith<$Res>? get region;$DistrictCopyWith<$Res>? get district;

}
/// @nodoc
class _$DataCopyWithImpl<$Res>
    implements $DataCopyWith<$Res> {
  _$DataCopyWithImpl(this._self, this._then);

  final Data _self;
  final $Res Function(Data) _then;

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? contract_id = freezed,Object? agent_id = freezed,Object? region_id = freezed,Object? district_id = freezed,Object? approved_by = freezed,Object? reason_by_agent = freezed,Object? comment_by_agent = freezed,Object? comment_by_approver = freezed,Object? status = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? contract = freezed,Object? region = freezed,Object? district = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,contract_id: freezed == contract_id ? _self.contract_id : contract_id // ignore: cast_nullable_to_non_nullable
as int?,agent_id: freezed == agent_id ? _self.agent_id : agent_id // ignore: cast_nullable_to_non_nullable
as int?,region_id: freezed == region_id ? _self.region_id : region_id // ignore: cast_nullable_to_non_nullable
as String?,district_id: freezed == district_id ? _self.district_id : district_id // ignore: cast_nullable_to_non_nullable
as String?,approved_by: freezed == approved_by ? _self.approved_by : approved_by // ignore: cast_nullable_to_non_nullable
as int?,reason_by_agent: freezed == reason_by_agent ? _self.reason_by_agent : reason_by_agent // ignore: cast_nullable_to_non_nullable
as String?,comment_by_agent: freezed == comment_by_agent ? _self.comment_by_agent : comment_by_agent // ignore: cast_nullable_to_non_nullable
as dynamic,comment_by_approver: freezed == comment_by_approver ? _self.comment_by_approver : comment_by_approver // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,contract: freezed == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as Contract?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as Region?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District?,
  ));
}
/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContractCopyWith<$Res>? get contract {
    if (_self.contract == null) {
    return null;
  }

  return $ContractCopyWith<$Res>(_self.contract!, (value) {
    return _then(_self.copyWith(contract: value));
  });
}/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RegionCopyWith<$Res>? get region {
    if (_self.region == null) {
    return null;
  }

  return $RegionCopyWith<$Res>(_self.region!, (value) {
    return _then(_self.copyWith(region: value));
  });
}/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DistrictCopyWith<$Res>? get district {
    if (_self.district == null) {
    return null;
  }

  return $DistrictCopyWith<$Res>(_self.district!, (value) {
    return _then(_self.copyWith(district: value));
  });
}
}


/// Adds pattern-matching-related methods to [Data].
extension DataPatterns on Data {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Data value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Data() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Data value)  $default,){
final _that = this;
switch (_that) {
case _Data():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Data value)?  $default,){
final _that = this;
switch (_that) {
case _Data() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'contract_id')  int? contract_id, @JsonKey(name: 'agent_id')  int? agent_id, @JsonKey(name: 'region_id')  String? region_id, @JsonKey(name: 'district_id')  String? district_id, @JsonKey(name: 'approved_by')  int? approved_by, @JsonKey(name: 'reason_by_agent')  String? reason_by_agent, @JsonKey(name: 'comment_by_agent')  dynamic comment_by_agent, @JsonKey(name: 'comment_by_approver')  String? comment_by_approver, @JsonKey(name: 'status')  String? status, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'contract')  Contract? contract, @JsonKey(name: 'region')  Region? region, @JsonKey(name: 'district')  District? district)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Data() when $default != null:
return $default(_that.id,_that.contract_id,_that.agent_id,_that.region_id,_that.district_id,_that.approved_by,_that.reason_by_agent,_that.comment_by_agent,_that.comment_by_approver,_that.status,_that.created_at,_that.updated_at,_that.contract,_that.region,_that.district);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'contract_id')  int? contract_id, @JsonKey(name: 'agent_id')  int? agent_id, @JsonKey(name: 'region_id')  String? region_id, @JsonKey(name: 'district_id')  String? district_id, @JsonKey(name: 'approved_by')  int? approved_by, @JsonKey(name: 'reason_by_agent')  String? reason_by_agent, @JsonKey(name: 'comment_by_agent')  dynamic comment_by_agent, @JsonKey(name: 'comment_by_approver')  String? comment_by_approver, @JsonKey(name: 'status')  String? status, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'contract')  Contract? contract, @JsonKey(name: 'region')  Region? region, @JsonKey(name: 'district')  District? district)  $default,) {final _that = this;
switch (_that) {
case _Data():
return $default(_that.id,_that.contract_id,_that.agent_id,_that.region_id,_that.district_id,_that.approved_by,_that.reason_by_agent,_that.comment_by_agent,_that.comment_by_approver,_that.status,_that.created_at,_that.updated_at,_that.contract,_that.region,_that.district);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'contract_id')  int? contract_id, @JsonKey(name: 'agent_id')  int? agent_id, @JsonKey(name: 'region_id')  String? region_id, @JsonKey(name: 'district_id')  String? district_id, @JsonKey(name: 'approved_by')  int? approved_by, @JsonKey(name: 'reason_by_agent')  String? reason_by_agent, @JsonKey(name: 'comment_by_agent')  dynamic comment_by_agent, @JsonKey(name: 'comment_by_approver')  String? comment_by_approver, @JsonKey(name: 'status')  String? status, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'contract')  Contract? contract, @JsonKey(name: 'region')  Region? region, @JsonKey(name: 'district')  District? district)?  $default,) {final _that = this;
switch (_that) {
case _Data() when $default != null:
return $default(_that.id,_that.contract_id,_that.agent_id,_that.region_id,_that.district_id,_that.approved_by,_that.reason_by_agent,_that.comment_by_agent,_that.comment_by_approver,_that.status,_that.created_at,_that.updated_at,_that.contract,_that.region,_that.district);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Data implements Data {
  const _Data({@JsonKey(name: 'id') this.id, @JsonKey(name: 'contract_id') this.contract_id, @JsonKey(name: 'agent_id') this.agent_id, @JsonKey(name: 'region_id') this.region_id, @JsonKey(name: 'district_id') this.district_id, @JsonKey(name: 'approved_by') this.approved_by, @JsonKey(name: 'reason_by_agent') this.reason_by_agent, @JsonKey(name: 'comment_by_agent') this.comment_by_agent, @JsonKey(name: 'comment_by_approver') this.comment_by_approver, @JsonKey(name: 'status') this.status, @JsonKey(name: 'created_at') this.created_at, @JsonKey(name: 'updated_at') this.updated_at, @JsonKey(name: 'contract') this.contract, @JsonKey(name: 'region') this.region, @JsonKey(name: 'district') this.district});
  factory _Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

@override@JsonKey(name: 'id') final  int? id;
@override@JsonKey(name: 'contract_id') final  int? contract_id;
@override@JsonKey(name: 'agent_id') final  int? agent_id;
@override@JsonKey(name: 'region_id') final  String? region_id;
@override@JsonKey(name: 'district_id') final  String? district_id;
@override@JsonKey(name: 'approved_by') final  int? approved_by;
@override@JsonKey(name: 'reason_by_agent') final  String? reason_by_agent;
@override@JsonKey(name: 'comment_by_agent') final  dynamic comment_by_agent;
@override@JsonKey(name: 'comment_by_approver') final  String? comment_by_approver;
@override@JsonKey(name: 'status') final  String? status;
@override@JsonKey(name: 'created_at') final  String? created_at;
@override@JsonKey(name: 'updated_at') final  String? updated_at;
@override@JsonKey(name: 'contract') final  Contract? contract;
@override@JsonKey(name: 'region') final  Region? region;
@override@JsonKey(name: 'district') final  District? district;

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataCopyWith<_Data> get copyWith => __$DataCopyWithImpl<_Data>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Data&&(identical(other.id, id) || other.id == id)&&(identical(other.contract_id, contract_id) || other.contract_id == contract_id)&&(identical(other.agent_id, agent_id) || other.agent_id == agent_id)&&(identical(other.region_id, region_id) || other.region_id == region_id)&&(identical(other.district_id, district_id) || other.district_id == district_id)&&(identical(other.approved_by, approved_by) || other.approved_by == approved_by)&&(identical(other.reason_by_agent, reason_by_agent) || other.reason_by_agent == reason_by_agent)&&const DeepCollectionEquality().equals(other.comment_by_agent, comment_by_agent)&&(identical(other.comment_by_approver, comment_by_approver) || other.comment_by_approver == comment_by_approver)&&(identical(other.status, status) || other.status == status)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.contract, contract) || other.contract == contract)&&(identical(other.region, region) || other.region == region)&&(identical(other.district, district) || other.district == district));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contract_id,agent_id,region_id,district_id,approved_by,reason_by_agent,const DeepCollectionEquality().hash(comment_by_agent),comment_by_approver,status,created_at,updated_at,contract,region,district);

@override
String toString() {
  return 'Data(id: $id, contract_id: $contract_id, agent_id: $agent_id, region_id: $region_id, district_id: $district_id, approved_by: $approved_by, reason_by_agent: $reason_by_agent, comment_by_agent: $comment_by_agent, comment_by_approver: $comment_by_approver, status: $status, created_at: $created_at, updated_at: $updated_at, contract: $contract, region: $region, district: $district)';
}


}

/// @nodoc
abstract mixin class _$DataCopyWith<$Res> implements $DataCopyWith<$Res> {
  factory _$DataCopyWith(_Data value, $Res Function(_Data) _then) = __$DataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'contract_id') int? contract_id,@JsonKey(name: 'agent_id') int? agent_id,@JsonKey(name: 'region_id') String? region_id,@JsonKey(name: 'district_id') String? district_id,@JsonKey(name: 'approved_by') int? approved_by,@JsonKey(name: 'reason_by_agent') String? reason_by_agent,@JsonKey(name: 'comment_by_agent') dynamic comment_by_agent,@JsonKey(name: 'comment_by_approver') String? comment_by_approver,@JsonKey(name: 'status') String? status,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at,@JsonKey(name: 'contract') Contract? contract,@JsonKey(name: 'region') Region? region,@JsonKey(name: 'district') District? district
});


@override $ContractCopyWith<$Res>? get contract;@override $RegionCopyWith<$Res>? get region;@override $DistrictCopyWith<$Res>? get district;

}
/// @nodoc
class __$DataCopyWithImpl<$Res>
    implements _$DataCopyWith<$Res> {
  __$DataCopyWithImpl(this._self, this._then);

  final _Data _self;
  final $Res Function(_Data) _then;

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? contract_id = freezed,Object? agent_id = freezed,Object? region_id = freezed,Object? district_id = freezed,Object? approved_by = freezed,Object? reason_by_agent = freezed,Object? comment_by_agent = freezed,Object? comment_by_approver = freezed,Object? status = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? contract = freezed,Object? region = freezed,Object? district = freezed,}) {
  return _then(_Data(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,contract_id: freezed == contract_id ? _self.contract_id : contract_id // ignore: cast_nullable_to_non_nullable
as int?,agent_id: freezed == agent_id ? _self.agent_id : agent_id // ignore: cast_nullable_to_non_nullable
as int?,region_id: freezed == region_id ? _self.region_id : region_id // ignore: cast_nullable_to_non_nullable
as String?,district_id: freezed == district_id ? _self.district_id : district_id // ignore: cast_nullable_to_non_nullable
as String?,approved_by: freezed == approved_by ? _self.approved_by : approved_by // ignore: cast_nullable_to_non_nullable
as int?,reason_by_agent: freezed == reason_by_agent ? _self.reason_by_agent : reason_by_agent // ignore: cast_nullable_to_non_nullable
as String?,comment_by_agent: freezed == comment_by_agent ? _self.comment_by_agent : comment_by_agent // ignore: cast_nullable_to_non_nullable
as dynamic,comment_by_approver: freezed == comment_by_approver ? _self.comment_by_approver : comment_by_approver // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,contract: freezed == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as Contract?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as Region?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District?,
  ));
}

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContractCopyWith<$Res>? get contract {
    if (_self.contract == null) {
    return null;
  }

  return $ContractCopyWith<$Res>(_self.contract!, (value) {
    return _then(_self.copyWith(contract: value));
  });
}/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RegionCopyWith<$Res>? get region {
    if (_self.region == null) {
    return null;
  }

  return $RegionCopyWith<$Res>(_self.region!, (value) {
    return _then(_self.copyWith(region: value));
  });
}/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DistrictCopyWith<$Res>? get district {
    if (_self.district == null) {
    return null;
  }

  return $DistrictCopyWith<$Res>(_self.district!, (value) {
    return _then(_self.copyWith(district: value));
  });
}
}


/// @nodoc
mixin _$Contract {

 int? get id; int? get client_id; int? get company_id; String? get contract_number; String? get start_date; String? get end_date; String? get contract_term; String? get monthly_debt; String? get contract_amount; String? get pre_pay; String? get total_paid_amount; int? get payment_date; String? get balance_amount; String? get current_balance_bmount; String? get overdue_amount; String? get partner; int? get partner_branch_id; String? get partner_branch; String? get underwriter; String? get overdue_stage; int? get overdue_time; String? get last_payment_time; dynamic get created_at; String? get updated_at; int? get is_debtor; int? get is_ended; String? get contract_status; int? get is_sud; String? get costs; States? get states; List<ContractCost>? get contractCosts;
/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContractCopyWith<Contract> get copyWith => _$ContractCopyWithImpl<Contract>(this as Contract, _$identity);

  /// Serializes this Contract to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Contract&&(identical(other.id, id) || other.id == id)&&(identical(other.client_id, client_id) || other.client_id == client_id)&&(identical(other.company_id, company_id) || other.company_id == company_id)&&(identical(other.contract_number, contract_number) || other.contract_number == contract_number)&&(identical(other.start_date, start_date) || other.start_date == start_date)&&(identical(other.end_date, end_date) || other.end_date == end_date)&&(identical(other.contract_term, contract_term) || other.contract_term == contract_term)&&(identical(other.monthly_debt, monthly_debt) || other.monthly_debt == monthly_debt)&&(identical(other.contract_amount, contract_amount) || other.contract_amount == contract_amount)&&(identical(other.pre_pay, pre_pay) || other.pre_pay == pre_pay)&&(identical(other.total_paid_amount, total_paid_amount) || other.total_paid_amount == total_paid_amount)&&(identical(other.payment_date, payment_date) || other.payment_date == payment_date)&&(identical(other.balance_amount, balance_amount) || other.balance_amount == balance_amount)&&(identical(other.current_balance_bmount, current_balance_bmount) || other.current_balance_bmount == current_balance_bmount)&&(identical(other.overdue_amount, overdue_amount) || other.overdue_amount == overdue_amount)&&(identical(other.partner, partner) || other.partner == partner)&&(identical(other.partner_branch_id, partner_branch_id) || other.partner_branch_id == partner_branch_id)&&(identical(other.partner_branch, partner_branch) || other.partner_branch == partner_branch)&&(identical(other.underwriter, underwriter) || other.underwriter == underwriter)&&(identical(other.overdue_stage, overdue_stage) || other.overdue_stage == overdue_stage)&&(identical(other.overdue_time, overdue_time) || other.overdue_time == overdue_time)&&(identical(other.last_payment_time, last_payment_time) || other.last_payment_time == last_payment_time)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.is_debtor, is_debtor) || other.is_debtor == is_debtor)&&(identical(other.is_ended, is_ended) || other.is_ended == is_ended)&&(identical(other.contract_status, contract_status) || other.contract_status == contract_status)&&(identical(other.is_sud, is_sud) || other.is_sud == is_sud)&&(identical(other.costs, costs) || other.costs == costs)&&(identical(other.states, states) || other.states == states)&&const DeepCollectionEquality().equals(other.contractCosts, contractCosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,client_id,company_id,contract_number,start_date,end_date,contract_term,monthly_debt,contract_amount,pre_pay,total_paid_amount,payment_date,balance_amount,current_balance_bmount,overdue_amount,partner,partner_branch_id,partner_branch,underwriter,overdue_stage,overdue_time,last_payment_time,const DeepCollectionEquality().hash(created_at),updated_at,is_debtor,is_ended,contract_status,is_sud,costs,states,const DeepCollectionEquality().hash(contractCosts)]);

@override
String toString() {
  return 'Contract(id: $id, client_id: $client_id, company_id: $company_id, contract_number: $contract_number, start_date: $start_date, end_date: $end_date, contract_term: $contract_term, monthly_debt: $monthly_debt, contract_amount: $contract_amount, pre_pay: $pre_pay, total_paid_amount: $total_paid_amount, payment_date: $payment_date, balance_amount: $balance_amount, current_balance_bmount: $current_balance_bmount, overdue_amount: $overdue_amount, partner: $partner, partner_branch_id: $partner_branch_id, partner_branch: $partner_branch, underwriter: $underwriter, overdue_stage: $overdue_stage, overdue_time: $overdue_time, last_payment_time: $last_payment_time, created_at: $created_at, updated_at: $updated_at, is_debtor: $is_debtor, is_ended: $is_ended, contract_status: $contract_status, is_sud: $is_sud, costs: $costs, states: $states, contractCosts: $contractCosts)';
}


}

/// @nodoc
abstract mixin class $ContractCopyWith<$Res>  {
  factory $ContractCopyWith(Contract value, $Res Function(Contract) _then) = _$ContractCopyWithImpl;
@useResult
$Res call({
 int? id, int? client_id, int? company_id, String? contract_number, String? start_date, String? end_date, String? contract_term, String? monthly_debt, String? contract_amount, String? pre_pay, String? total_paid_amount, int? payment_date, String? balance_amount, String? current_balance_bmount, String? overdue_amount, String? partner, int? partner_branch_id, String? partner_branch, String? underwriter, String? overdue_stage, int? overdue_time, String? last_payment_time, dynamic created_at, String? updated_at, int? is_debtor, int? is_ended, String? contract_status, int? is_sud, String? costs, States? states, List<ContractCost>? contractCosts
});


$StatesCopyWith<$Res>? get states;

}
/// @nodoc
class _$ContractCopyWithImpl<$Res>
    implements $ContractCopyWith<$Res> {
  _$ContractCopyWithImpl(this._self, this._then);

  final Contract _self;
  final $Res Function(Contract) _then;

/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? client_id = freezed,Object? company_id = freezed,Object? contract_number = freezed,Object? start_date = freezed,Object? end_date = freezed,Object? contract_term = freezed,Object? monthly_debt = freezed,Object? contract_amount = freezed,Object? pre_pay = freezed,Object? total_paid_amount = freezed,Object? payment_date = freezed,Object? balance_amount = freezed,Object? current_balance_bmount = freezed,Object? overdue_amount = freezed,Object? partner = freezed,Object? partner_branch_id = freezed,Object? partner_branch = freezed,Object? underwriter = freezed,Object? overdue_stage = freezed,Object? overdue_time = freezed,Object? last_payment_time = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? is_debtor = freezed,Object? is_ended = freezed,Object? contract_status = freezed,Object? is_sud = freezed,Object? costs = freezed,Object? states = freezed,Object? contractCosts = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,client_id: freezed == client_id ? _self.client_id : client_id // ignore: cast_nullable_to_non_nullable
as int?,company_id: freezed == company_id ? _self.company_id : company_id // ignore: cast_nullable_to_non_nullable
as int?,contract_number: freezed == contract_number ? _self.contract_number : contract_number // ignore: cast_nullable_to_non_nullable
as String?,start_date: freezed == start_date ? _self.start_date : start_date // ignore: cast_nullable_to_non_nullable
as String?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,contract_term: freezed == contract_term ? _self.contract_term : contract_term // ignore: cast_nullable_to_non_nullable
as String?,monthly_debt: freezed == monthly_debt ? _self.monthly_debt : monthly_debt // ignore: cast_nullable_to_non_nullable
as String?,contract_amount: freezed == contract_amount ? _self.contract_amount : contract_amount // ignore: cast_nullable_to_non_nullable
as String?,pre_pay: freezed == pre_pay ? _self.pre_pay : pre_pay // ignore: cast_nullable_to_non_nullable
as String?,total_paid_amount: freezed == total_paid_amount ? _self.total_paid_amount : total_paid_amount // ignore: cast_nullable_to_non_nullable
as String?,payment_date: freezed == payment_date ? _self.payment_date : payment_date // ignore: cast_nullable_to_non_nullable
as int?,balance_amount: freezed == balance_amount ? _self.balance_amount : balance_amount // ignore: cast_nullable_to_non_nullable
as String?,current_balance_bmount: freezed == current_balance_bmount ? _self.current_balance_bmount : current_balance_bmount // ignore: cast_nullable_to_non_nullable
as String?,overdue_amount: freezed == overdue_amount ? _self.overdue_amount : overdue_amount // ignore: cast_nullable_to_non_nullable
as String?,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as String?,partner_branch_id: freezed == partner_branch_id ? _self.partner_branch_id : partner_branch_id // ignore: cast_nullable_to_non_nullable
as int?,partner_branch: freezed == partner_branch ? _self.partner_branch : partner_branch // ignore: cast_nullable_to_non_nullable
as String?,underwriter: freezed == underwriter ? _self.underwriter : underwriter // ignore: cast_nullable_to_non_nullable
as String?,overdue_stage: freezed == overdue_stage ? _self.overdue_stage : overdue_stage // ignore: cast_nullable_to_non_nullable
as String?,overdue_time: freezed == overdue_time ? _self.overdue_time : overdue_time // ignore: cast_nullable_to_non_nullable
as int?,last_payment_time: freezed == last_payment_time ? _self.last_payment_time : last_payment_time // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,is_debtor: freezed == is_debtor ? _self.is_debtor : is_debtor // ignore: cast_nullable_to_non_nullable
as int?,is_ended: freezed == is_ended ? _self.is_ended : is_ended // ignore: cast_nullable_to_non_nullable
as int?,contract_status: freezed == contract_status ? _self.contract_status : contract_status // ignore: cast_nullable_to_non_nullable
as String?,is_sud: freezed == is_sud ? _self.is_sud : is_sud // ignore: cast_nullable_to_non_nullable
as int?,costs: freezed == costs ? _self.costs : costs // ignore: cast_nullable_to_non_nullable
as String?,states: freezed == states ? _self.states : states // ignore: cast_nullable_to_non_nullable
as States?,contractCosts: freezed == contractCosts ? _self.contractCosts : contractCosts // ignore: cast_nullable_to_non_nullable
as List<ContractCost>?,
  ));
}
/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StatesCopyWith<$Res>? get states {
    if (_self.states == null) {
    return null;
  }

  return $StatesCopyWith<$Res>(_self.states!, (value) {
    return _then(_self.copyWith(states: value));
  });
}
}


/// Adds pattern-matching-related methods to [Contract].
extension ContractPatterns on Contract {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Contract value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Contract() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Contract value)  $default,){
final _that = this;
switch (_that) {
case _Contract():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Contract value)?  $default,){
final _that = this;
switch (_that) {
case _Contract() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int? client_id,  int? company_id,  String? contract_number,  String? start_date,  String? end_date,  String? contract_term,  String? monthly_debt,  String? contract_amount,  String? pre_pay,  String? total_paid_amount,  int? payment_date,  String? balance_amount,  String? current_balance_bmount,  String? overdue_amount,  String? partner,  int? partner_branch_id,  String? partner_branch,  String? underwriter,  String? overdue_stage,  int? overdue_time,  String? last_payment_time,  dynamic created_at,  String? updated_at,  int? is_debtor,  int? is_ended,  String? contract_status,  int? is_sud,  String? costs,  States? states,  List<ContractCost>? contractCosts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Contract() when $default != null:
return $default(_that.id,_that.client_id,_that.company_id,_that.contract_number,_that.start_date,_that.end_date,_that.contract_term,_that.monthly_debt,_that.contract_amount,_that.pre_pay,_that.total_paid_amount,_that.payment_date,_that.balance_amount,_that.current_balance_bmount,_that.overdue_amount,_that.partner,_that.partner_branch_id,_that.partner_branch,_that.underwriter,_that.overdue_stage,_that.overdue_time,_that.last_payment_time,_that.created_at,_that.updated_at,_that.is_debtor,_that.is_ended,_that.contract_status,_that.is_sud,_that.costs,_that.states,_that.contractCosts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int? client_id,  int? company_id,  String? contract_number,  String? start_date,  String? end_date,  String? contract_term,  String? monthly_debt,  String? contract_amount,  String? pre_pay,  String? total_paid_amount,  int? payment_date,  String? balance_amount,  String? current_balance_bmount,  String? overdue_amount,  String? partner,  int? partner_branch_id,  String? partner_branch,  String? underwriter,  String? overdue_stage,  int? overdue_time,  String? last_payment_time,  dynamic created_at,  String? updated_at,  int? is_debtor,  int? is_ended,  String? contract_status,  int? is_sud,  String? costs,  States? states,  List<ContractCost>? contractCosts)  $default,) {final _that = this;
switch (_that) {
case _Contract():
return $default(_that.id,_that.client_id,_that.company_id,_that.contract_number,_that.start_date,_that.end_date,_that.contract_term,_that.monthly_debt,_that.contract_amount,_that.pre_pay,_that.total_paid_amount,_that.payment_date,_that.balance_amount,_that.current_balance_bmount,_that.overdue_amount,_that.partner,_that.partner_branch_id,_that.partner_branch,_that.underwriter,_that.overdue_stage,_that.overdue_time,_that.last_payment_time,_that.created_at,_that.updated_at,_that.is_debtor,_that.is_ended,_that.contract_status,_that.is_sud,_that.costs,_that.states,_that.contractCosts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int? client_id,  int? company_id,  String? contract_number,  String? start_date,  String? end_date,  String? contract_term,  String? monthly_debt,  String? contract_amount,  String? pre_pay,  String? total_paid_amount,  int? payment_date,  String? balance_amount,  String? current_balance_bmount,  String? overdue_amount,  String? partner,  int? partner_branch_id,  String? partner_branch,  String? underwriter,  String? overdue_stage,  int? overdue_time,  String? last_payment_time,  dynamic created_at,  String? updated_at,  int? is_debtor,  int? is_ended,  String? contract_status,  int? is_sud,  String? costs,  States? states,  List<ContractCost>? contractCosts)?  $default,) {final _that = this;
switch (_that) {
case _Contract() when $default != null:
return $default(_that.id,_that.client_id,_that.company_id,_that.contract_number,_that.start_date,_that.end_date,_that.contract_term,_that.monthly_debt,_that.contract_amount,_that.pre_pay,_that.total_paid_amount,_that.payment_date,_that.balance_amount,_that.current_balance_bmount,_that.overdue_amount,_that.partner,_that.partner_branch_id,_that.partner_branch,_that.underwriter,_that.overdue_stage,_that.overdue_time,_that.last_payment_time,_that.created_at,_that.updated_at,_that.is_debtor,_that.is_ended,_that.contract_status,_that.is_sud,_that.costs,_that.states,_that.contractCosts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Contract implements Contract {
  const _Contract({this.id, this.client_id, this.company_id, this.contract_number, this.start_date, this.end_date, this.contract_term, this.monthly_debt, this.contract_amount, this.pre_pay, this.total_paid_amount, this.payment_date, this.balance_amount, this.current_balance_bmount, this.overdue_amount, this.partner, this.partner_branch_id, this.partner_branch, this.underwriter, this.overdue_stage, this.overdue_time, this.last_payment_time, this.created_at, this.updated_at, this.is_debtor, this.is_ended, this.contract_status, this.is_sud, this.costs, this.states, final  List<ContractCost>? contractCosts}): _contractCosts = contractCosts;
  factory _Contract.fromJson(Map<String, dynamic> json) => _$ContractFromJson(json);

@override final  int? id;
@override final  int? client_id;
@override final  int? company_id;
@override final  String? contract_number;
@override final  String? start_date;
@override final  String? end_date;
@override final  String? contract_term;
@override final  String? monthly_debt;
@override final  String? contract_amount;
@override final  String? pre_pay;
@override final  String? total_paid_amount;
@override final  int? payment_date;
@override final  String? balance_amount;
@override final  String? current_balance_bmount;
@override final  String? overdue_amount;
@override final  String? partner;
@override final  int? partner_branch_id;
@override final  String? partner_branch;
@override final  String? underwriter;
@override final  String? overdue_stage;
@override final  int? overdue_time;
@override final  String? last_payment_time;
@override final  dynamic created_at;
@override final  String? updated_at;
@override final  int? is_debtor;
@override final  int? is_ended;
@override final  String? contract_status;
@override final  int? is_sud;
@override final  String? costs;
@override final  States? states;
 final  List<ContractCost>? _contractCosts;
@override List<ContractCost>? get contractCosts {
  final value = _contractCosts;
  if (value == null) return null;
  if (_contractCosts is EqualUnmodifiableListView) return _contractCosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContractCopyWith<_Contract> get copyWith => __$ContractCopyWithImpl<_Contract>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContractToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Contract&&(identical(other.id, id) || other.id == id)&&(identical(other.client_id, client_id) || other.client_id == client_id)&&(identical(other.company_id, company_id) || other.company_id == company_id)&&(identical(other.contract_number, contract_number) || other.contract_number == contract_number)&&(identical(other.start_date, start_date) || other.start_date == start_date)&&(identical(other.end_date, end_date) || other.end_date == end_date)&&(identical(other.contract_term, contract_term) || other.contract_term == contract_term)&&(identical(other.monthly_debt, monthly_debt) || other.monthly_debt == monthly_debt)&&(identical(other.contract_amount, contract_amount) || other.contract_amount == contract_amount)&&(identical(other.pre_pay, pre_pay) || other.pre_pay == pre_pay)&&(identical(other.total_paid_amount, total_paid_amount) || other.total_paid_amount == total_paid_amount)&&(identical(other.payment_date, payment_date) || other.payment_date == payment_date)&&(identical(other.balance_amount, balance_amount) || other.balance_amount == balance_amount)&&(identical(other.current_balance_bmount, current_balance_bmount) || other.current_balance_bmount == current_balance_bmount)&&(identical(other.overdue_amount, overdue_amount) || other.overdue_amount == overdue_amount)&&(identical(other.partner, partner) || other.partner == partner)&&(identical(other.partner_branch_id, partner_branch_id) || other.partner_branch_id == partner_branch_id)&&(identical(other.partner_branch, partner_branch) || other.partner_branch == partner_branch)&&(identical(other.underwriter, underwriter) || other.underwriter == underwriter)&&(identical(other.overdue_stage, overdue_stage) || other.overdue_stage == overdue_stage)&&(identical(other.overdue_time, overdue_time) || other.overdue_time == overdue_time)&&(identical(other.last_payment_time, last_payment_time) || other.last_payment_time == last_payment_time)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.is_debtor, is_debtor) || other.is_debtor == is_debtor)&&(identical(other.is_ended, is_ended) || other.is_ended == is_ended)&&(identical(other.contract_status, contract_status) || other.contract_status == contract_status)&&(identical(other.is_sud, is_sud) || other.is_sud == is_sud)&&(identical(other.costs, costs) || other.costs == costs)&&(identical(other.states, states) || other.states == states)&&const DeepCollectionEquality().equals(other._contractCosts, _contractCosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,client_id,company_id,contract_number,start_date,end_date,contract_term,monthly_debt,contract_amount,pre_pay,total_paid_amount,payment_date,balance_amount,current_balance_bmount,overdue_amount,partner,partner_branch_id,partner_branch,underwriter,overdue_stage,overdue_time,last_payment_time,const DeepCollectionEquality().hash(created_at),updated_at,is_debtor,is_ended,contract_status,is_sud,costs,states,const DeepCollectionEquality().hash(_contractCosts)]);

@override
String toString() {
  return 'Contract(id: $id, client_id: $client_id, company_id: $company_id, contract_number: $contract_number, start_date: $start_date, end_date: $end_date, contract_term: $contract_term, monthly_debt: $monthly_debt, contract_amount: $contract_amount, pre_pay: $pre_pay, total_paid_amount: $total_paid_amount, payment_date: $payment_date, balance_amount: $balance_amount, current_balance_bmount: $current_balance_bmount, overdue_amount: $overdue_amount, partner: $partner, partner_branch_id: $partner_branch_id, partner_branch: $partner_branch, underwriter: $underwriter, overdue_stage: $overdue_stage, overdue_time: $overdue_time, last_payment_time: $last_payment_time, created_at: $created_at, updated_at: $updated_at, is_debtor: $is_debtor, is_ended: $is_ended, contract_status: $contract_status, is_sud: $is_sud, costs: $costs, states: $states, contractCosts: $contractCosts)';
}


}

/// @nodoc
abstract mixin class _$ContractCopyWith<$Res> implements $ContractCopyWith<$Res> {
  factory _$ContractCopyWith(_Contract value, $Res Function(_Contract) _then) = __$ContractCopyWithImpl;
@override @useResult
$Res call({
 int? id, int? client_id, int? company_id, String? contract_number, String? start_date, String? end_date, String? contract_term, String? monthly_debt, String? contract_amount, String? pre_pay, String? total_paid_amount, int? payment_date, String? balance_amount, String? current_balance_bmount, String? overdue_amount, String? partner, int? partner_branch_id, String? partner_branch, String? underwriter, String? overdue_stage, int? overdue_time, String? last_payment_time, dynamic created_at, String? updated_at, int? is_debtor, int? is_ended, String? contract_status, int? is_sud, String? costs, States? states, List<ContractCost>? contractCosts
});


@override $StatesCopyWith<$Res>? get states;

}
/// @nodoc
class __$ContractCopyWithImpl<$Res>
    implements _$ContractCopyWith<$Res> {
  __$ContractCopyWithImpl(this._self, this._then);

  final _Contract _self;
  final $Res Function(_Contract) _then;

/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? client_id = freezed,Object? company_id = freezed,Object? contract_number = freezed,Object? start_date = freezed,Object? end_date = freezed,Object? contract_term = freezed,Object? monthly_debt = freezed,Object? contract_amount = freezed,Object? pre_pay = freezed,Object? total_paid_amount = freezed,Object? payment_date = freezed,Object? balance_amount = freezed,Object? current_balance_bmount = freezed,Object? overdue_amount = freezed,Object? partner = freezed,Object? partner_branch_id = freezed,Object? partner_branch = freezed,Object? underwriter = freezed,Object? overdue_stage = freezed,Object? overdue_time = freezed,Object? last_payment_time = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? is_debtor = freezed,Object? is_ended = freezed,Object? contract_status = freezed,Object? is_sud = freezed,Object? costs = freezed,Object? states = freezed,Object? contractCosts = freezed,}) {
  return _then(_Contract(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,client_id: freezed == client_id ? _self.client_id : client_id // ignore: cast_nullable_to_non_nullable
as int?,company_id: freezed == company_id ? _self.company_id : company_id // ignore: cast_nullable_to_non_nullable
as int?,contract_number: freezed == contract_number ? _self.contract_number : contract_number // ignore: cast_nullable_to_non_nullable
as String?,start_date: freezed == start_date ? _self.start_date : start_date // ignore: cast_nullable_to_non_nullable
as String?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,contract_term: freezed == contract_term ? _self.contract_term : contract_term // ignore: cast_nullable_to_non_nullable
as String?,monthly_debt: freezed == monthly_debt ? _self.monthly_debt : monthly_debt // ignore: cast_nullable_to_non_nullable
as String?,contract_amount: freezed == contract_amount ? _self.contract_amount : contract_amount // ignore: cast_nullable_to_non_nullable
as String?,pre_pay: freezed == pre_pay ? _self.pre_pay : pre_pay // ignore: cast_nullable_to_non_nullable
as String?,total_paid_amount: freezed == total_paid_amount ? _self.total_paid_amount : total_paid_amount // ignore: cast_nullable_to_non_nullable
as String?,payment_date: freezed == payment_date ? _self.payment_date : payment_date // ignore: cast_nullable_to_non_nullable
as int?,balance_amount: freezed == balance_amount ? _self.balance_amount : balance_amount // ignore: cast_nullable_to_non_nullable
as String?,current_balance_bmount: freezed == current_balance_bmount ? _self.current_balance_bmount : current_balance_bmount // ignore: cast_nullable_to_non_nullable
as String?,overdue_amount: freezed == overdue_amount ? _self.overdue_amount : overdue_amount // ignore: cast_nullable_to_non_nullable
as String?,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as String?,partner_branch_id: freezed == partner_branch_id ? _self.partner_branch_id : partner_branch_id // ignore: cast_nullable_to_non_nullable
as int?,partner_branch: freezed == partner_branch ? _self.partner_branch : partner_branch // ignore: cast_nullable_to_non_nullable
as String?,underwriter: freezed == underwriter ? _self.underwriter : underwriter // ignore: cast_nullable_to_non_nullable
as String?,overdue_stage: freezed == overdue_stage ? _self.overdue_stage : overdue_stage // ignore: cast_nullable_to_non_nullable
as String?,overdue_time: freezed == overdue_time ? _self.overdue_time : overdue_time // ignore: cast_nullable_to_non_nullable
as int?,last_payment_time: freezed == last_payment_time ? _self.last_payment_time : last_payment_time // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,is_debtor: freezed == is_debtor ? _self.is_debtor : is_debtor // ignore: cast_nullable_to_non_nullable
as int?,is_ended: freezed == is_ended ? _self.is_ended : is_ended // ignore: cast_nullable_to_non_nullable
as int?,contract_status: freezed == contract_status ? _self.contract_status : contract_status // ignore: cast_nullable_to_non_nullable
as String?,is_sud: freezed == is_sud ? _self.is_sud : is_sud // ignore: cast_nullable_to_non_nullable
as int?,costs: freezed == costs ? _self.costs : costs // ignore: cast_nullable_to_non_nullable
as String?,states: freezed == states ? _self.states : states // ignore: cast_nullable_to_non_nullable
as States?,contractCosts: freezed == contractCosts ? _self._contractCosts : contractCosts // ignore: cast_nullable_to_non_nullable
as List<ContractCost>?,
  ));
}

/// Create a copy of Contract
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StatesCopyWith<$Res>? get states {
    if (_self.states == null) {
    return null;
  }

  return $StatesCopyWith<$Res>(_self.states!, (value) {
    return _then(_self.copyWith(states: value));
  });
}
}


/// @nodoc
mixin _$ContractCost {

 int? get id; int? get contract_id; String? get name; String? get amount; String? get paid_amount; String? get status; dynamic get description; String? get created_at; String? get updated_at; String? get originator_type; String? get originator_id;
/// Create a copy of ContractCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContractCostCopyWith<ContractCost> get copyWith => _$ContractCostCopyWithImpl<ContractCost>(this as ContractCost, _$identity);

  /// Serializes this ContractCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContractCost&&(identical(other.id, id) || other.id == id)&&(identical(other.contract_id, contract_id) || other.contract_id == contract_id)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paid_amount, paid_amount) || other.paid_amount == paid_amount)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.description, description)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.originator_type, originator_type) || other.originator_type == originator_type)&&(identical(other.originator_id, originator_id) || other.originator_id == originator_id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contract_id,name,amount,paid_amount,status,const DeepCollectionEquality().hash(description),created_at,updated_at,originator_type,originator_id);

@override
String toString() {
  return 'ContractCost(id: $id, contract_id: $contract_id, name: $name, amount: $amount, paid_amount: $paid_amount, status: $status, description: $description, created_at: $created_at, updated_at: $updated_at, originator_type: $originator_type, originator_id: $originator_id)';
}


}

/// @nodoc
abstract mixin class $ContractCostCopyWith<$Res>  {
  factory $ContractCostCopyWith(ContractCost value, $Res Function(ContractCost) _then) = _$ContractCostCopyWithImpl;
@useResult
$Res call({
 int? id, int? contract_id, String? name, String? amount, String? paid_amount, String? status, dynamic description, String? created_at, String? updated_at, String? originator_type, String? originator_id
});




}
/// @nodoc
class _$ContractCostCopyWithImpl<$Res>
    implements $ContractCostCopyWith<$Res> {
  _$ContractCostCopyWithImpl(this._self, this._then);

  final ContractCost _self;
  final $Res Function(ContractCost) _then;

/// Create a copy of ContractCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? contract_id = freezed,Object? name = freezed,Object? amount = freezed,Object? paid_amount = freezed,Object? status = freezed,Object? description = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? originator_type = freezed,Object? originator_id = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,contract_id: freezed == contract_id ? _self.contract_id : contract_id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,paid_amount: freezed == paid_amount ? _self.paid_amount : paid_amount // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as dynamic,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,originator_type: freezed == originator_type ? _self.originator_type : originator_type // ignore: cast_nullable_to_non_nullable
as String?,originator_id: freezed == originator_id ? _self.originator_id : originator_id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContractCost].
extension ContractCostPatterns on ContractCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContractCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContractCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContractCost value)  $default,){
final _that = this;
switch (_that) {
case _ContractCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContractCost value)?  $default,){
final _that = this;
switch (_that) {
case _ContractCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int? contract_id,  String? name,  String? amount,  String? paid_amount,  String? status,  dynamic description,  String? created_at,  String? updated_at,  String? originator_type,  String? originator_id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContractCost() when $default != null:
return $default(_that.id,_that.contract_id,_that.name,_that.amount,_that.paid_amount,_that.status,_that.description,_that.created_at,_that.updated_at,_that.originator_type,_that.originator_id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int? contract_id,  String? name,  String? amount,  String? paid_amount,  String? status,  dynamic description,  String? created_at,  String? updated_at,  String? originator_type,  String? originator_id)  $default,) {final _that = this;
switch (_that) {
case _ContractCost():
return $default(_that.id,_that.contract_id,_that.name,_that.amount,_that.paid_amount,_that.status,_that.description,_that.created_at,_that.updated_at,_that.originator_type,_that.originator_id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int? contract_id,  String? name,  String? amount,  String? paid_amount,  String? status,  dynamic description,  String? created_at,  String? updated_at,  String? originator_type,  String? originator_id)?  $default,) {final _that = this;
switch (_that) {
case _ContractCost() when $default != null:
return $default(_that.id,_that.contract_id,_that.name,_that.amount,_that.paid_amount,_that.status,_that.description,_that.created_at,_that.updated_at,_that.originator_type,_that.originator_id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContractCost implements ContractCost {
  const _ContractCost({this.id, this.contract_id, this.name, this.amount, this.paid_amount, this.status, this.description, this.created_at, this.updated_at, this.originator_type, this.originator_id});
  factory _ContractCost.fromJson(Map<String, dynamic> json) => _$ContractCostFromJson(json);

@override final  int? id;
@override final  int? contract_id;
@override final  String? name;
@override final  String? amount;
@override final  String? paid_amount;
@override final  String? status;
@override final  dynamic description;
@override final  String? created_at;
@override final  String? updated_at;
@override final  String? originator_type;
@override final  String? originator_id;

/// Create a copy of ContractCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContractCostCopyWith<_ContractCost> get copyWith => __$ContractCostCopyWithImpl<_ContractCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContractCostToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContractCost&&(identical(other.id, id) || other.id == id)&&(identical(other.contract_id, contract_id) || other.contract_id == contract_id)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paid_amount, paid_amount) || other.paid_amount == paid_amount)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.description, description)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&(identical(other.originator_type, originator_type) || other.originator_type == originator_type)&&(identical(other.originator_id, originator_id) || other.originator_id == originator_id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,contract_id,name,amount,paid_amount,status,const DeepCollectionEquality().hash(description),created_at,updated_at,originator_type,originator_id);

@override
String toString() {
  return 'ContractCost(id: $id, contract_id: $contract_id, name: $name, amount: $amount, paid_amount: $paid_amount, status: $status, description: $description, created_at: $created_at, updated_at: $updated_at, originator_type: $originator_type, originator_id: $originator_id)';
}


}

/// @nodoc
abstract mixin class _$ContractCostCopyWith<$Res> implements $ContractCostCopyWith<$Res> {
  factory _$ContractCostCopyWith(_ContractCost value, $Res Function(_ContractCost) _then) = __$ContractCostCopyWithImpl;
@override @useResult
$Res call({
 int? id, int? contract_id, String? name, String? amount, String? paid_amount, String? status, dynamic description, String? created_at, String? updated_at, String? originator_type, String? originator_id
});




}
/// @nodoc
class __$ContractCostCopyWithImpl<$Res>
    implements _$ContractCostCopyWith<$Res> {
  __$ContractCostCopyWithImpl(this._self, this._then);

  final _ContractCost _self;
  final $Res Function(_ContractCost) _then;

/// Create a copy of ContractCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? contract_id = freezed,Object? name = freezed,Object? amount = freezed,Object? paid_amount = freezed,Object? status = freezed,Object? description = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? originator_type = freezed,Object? originator_id = freezed,}) {
  return _then(_ContractCost(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,contract_id: freezed == contract_id ? _self.contract_id : contract_id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,paid_amount: freezed == paid_amount ? _self.paid_amount : paid_amount // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as dynamic,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,originator_type: freezed == originator_type ? _self.originator_type : originator_type // ignore: cast_nullable_to_non_nullable
as String?,originator_id: freezed == originator_id ? _self.originator_id : originator_id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$States {

 dynamic get today; dynamic get pre; dynamic get delay_30; dynamic get calls_delay_30_one; dynamic get calls_delay_30_two; dynamic get calls_delay_30_three; dynamic get delay_60; dynamic get delay_90; dynamic get call_payment;
/// Create a copy of States
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatesCopyWith<States> get copyWith => _$StatesCopyWithImpl<States>(this as States, _$identity);

  /// Serializes this States to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is States&&const DeepCollectionEquality().equals(other.today, today)&&const DeepCollectionEquality().equals(other.pre, pre)&&const DeepCollectionEquality().equals(other.delay_30, delay_30)&&const DeepCollectionEquality().equals(other.calls_delay_30_one, calls_delay_30_one)&&const DeepCollectionEquality().equals(other.calls_delay_30_two, calls_delay_30_two)&&const DeepCollectionEquality().equals(other.calls_delay_30_three, calls_delay_30_three)&&const DeepCollectionEquality().equals(other.delay_60, delay_60)&&const DeepCollectionEquality().equals(other.delay_90, delay_90)&&const DeepCollectionEquality().equals(other.call_payment, call_payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(today),const DeepCollectionEquality().hash(pre),const DeepCollectionEquality().hash(delay_30),const DeepCollectionEquality().hash(calls_delay_30_one),const DeepCollectionEquality().hash(calls_delay_30_two),const DeepCollectionEquality().hash(calls_delay_30_three),const DeepCollectionEquality().hash(delay_60),const DeepCollectionEquality().hash(delay_90),const DeepCollectionEquality().hash(call_payment));

@override
String toString() {
  return 'States(today: $today, pre: $pre, delay_30: $delay_30, calls_delay_30_one: $calls_delay_30_one, calls_delay_30_two: $calls_delay_30_two, calls_delay_30_three: $calls_delay_30_three, delay_60: $delay_60, delay_90: $delay_90, call_payment: $call_payment)';
}


}

/// @nodoc
abstract mixin class $StatesCopyWith<$Res>  {
  factory $StatesCopyWith(States value, $Res Function(States) _then) = _$StatesCopyWithImpl;
@useResult
$Res call({
 dynamic today, dynamic pre, dynamic delay_30, dynamic calls_delay_30_one, dynamic calls_delay_30_two, dynamic calls_delay_30_three, dynamic delay_60, dynamic delay_90, dynamic call_payment
});




}
/// @nodoc
class _$StatesCopyWithImpl<$Res>
    implements $StatesCopyWith<$Res> {
  _$StatesCopyWithImpl(this._self, this._then);

  final States _self;
  final $Res Function(States) _then;

/// Create a copy of States
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = freezed,Object? pre = freezed,Object? delay_30 = freezed,Object? calls_delay_30_one = freezed,Object? calls_delay_30_two = freezed,Object? calls_delay_30_three = freezed,Object? delay_60 = freezed,Object? delay_90 = freezed,Object? call_payment = freezed,}) {
  return _then(_self.copyWith(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as dynamic,pre: freezed == pre ? _self.pre : pre // ignore: cast_nullable_to_non_nullable
as dynamic,delay_30: freezed == delay_30 ? _self.delay_30 : delay_30 // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_one: freezed == calls_delay_30_one ? _self.calls_delay_30_one : calls_delay_30_one // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_two: freezed == calls_delay_30_two ? _self.calls_delay_30_two : calls_delay_30_two // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_three: freezed == calls_delay_30_three ? _self.calls_delay_30_three : calls_delay_30_three // ignore: cast_nullable_to_non_nullable
as dynamic,delay_60: freezed == delay_60 ? _self.delay_60 : delay_60 // ignore: cast_nullable_to_non_nullable
as dynamic,delay_90: freezed == delay_90 ? _self.delay_90 : delay_90 // ignore: cast_nullable_to_non_nullable
as dynamic,call_payment: freezed == call_payment ? _self.call_payment : call_payment // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}

}


/// Adds pattern-matching-related methods to [States].
extension StatesPatterns on States {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _States value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _States() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _States value)  $default,){
final _that = this;
switch (_that) {
case _States():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _States value)?  $default,){
final _that = this;
switch (_that) {
case _States() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( dynamic today,  dynamic pre,  dynamic delay_30,  dynamic calls_delay_30_one,  dynamic calls_delay_30_two,  dynamic calls_delay_30_three,  dynamic delay_60,  dynamic delay_90,  dynamic call_payment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _States() when $default != null:
return $default(_that.today,_that.pre,_that.delay_30,_that.calls_delay_30_one,_that.calls_delay_30_two,_that.calls_delay_30_three,_that.delay_60,_that.delay_90,_that.call_payment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( dynamic today,  dynamic pre,  dynamic delay_30,  dynamic calls_delay_30_one,  dynamic calls_delay_30_two,  dynamic calls_delay_30_three,  dynamic delay_60,  dynamic delay_90,  dynamic call_payment)  $default,) {final _that = this;
switch (_that) {
case _States():
return $default(_that.today,_that.pre,_that.delay_30,_that.calls_delay_30_one,_that.calls_delay_30_two,_that.calls_delay_30_three,_that.delay_60,_that.delay_90,_that.call_payment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( dynamic today,  dynamic pre,  dynamic delay_30,  dynamic calls_delay_30_one,  dynamic calls_delay_30_two,  dynamic calls_delay_30_three,  dynamic delay_60,  dynamic delay_90,  dynamic call_payment)?  $default,) {final _that = this;
switch (_that) {
case _States() when $default != null:
return $default(_that.today,_that.pre,_that.delay_30,_that.calls_delay_30_one,_that.calls_delay_30_two,_that.calls_delay_30_three,_that.delay_60,_that.delay_90,_that.call_payment);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _States implements States {
  const _States({this.today, this.pre, this.delay_30, this.calls_delay_30_one, this.calls_delay_30_two, this.calls_delay_30_three, this.delay_60, this.delay_90, this.call_payment});
  factory _States.fromJson(Map<String, dynamic> json) => _$StatesFromJson(json);

@override final  dynamic today;
@override final  dynamic pre;
@override final  dynamic delay_30;
@override final  dynamic calls_delay_30_one;
@override final  dynamic calls_delay_30_two;
@override final  dynamic calls_delay_30_three;
@override final  dynamic delay_60;
@override final  dynamic delay_90;
@override final  dynamic call_payment;

/// Create a copy of States
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatesCopyWith<_States> get copyWith => __$StatesCopyWithImpl<_States>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StatesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _States&&const DeepCollectionEquality().equals(other.today, today)&&const DeepCollectionEquality().equals(other.pre, pre)&&const DeepCollectionEquality().equals(other.delay_30, delay_30)&&const DeepCollectionEquality().equals(other.calls_delay_30_one, calls_delay_30_one)&&const DeepCollectionEquality().equals(other.calls_delay_30_two, calls_delay_30_two)&&const DeepCollectionEquality().equals(other.calls_delay_30_three, calls_delay_30_three)&&const DeepCollectionEquality().equals(other.delay_60, delay_60)&&const DeepCollectionEquality().equals(other.delay_90, delay_90)&&const DeepCollectionEquality().equals(other.call_payment, call_payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(today),const DeepCollectionEquality().hash(pre),const DeepCollectionEquality().hash(delay_30),const DeepCollectionEquality().hash(calls_delay_30_one),const DeepCollectionEquality().hash(calls_delay_30_two),const DeepCollectionEquality().hash(calls_delay_30_three),const DeepCollectionEquality().hash(delay_60),const DeepCollectionEquality().hash(delay_90),const DeepCollectionEquality().hash(call_payment));

@override
String toString() {
  return 'States(today: $today, pre: $pre, delay_30: $delay_30, calls_delay_30_one: $calls_delay_30_one, calls_delay_30_two: $calls_delay_30_two, calls_delay_30_three: $calls_delay_30_three, delay_60: $delay_60, delay_90: $delay_90, call_payment: $call_payment)';
}


}

/// @nodoc
abstract mixin class _$StatesCopyWith<$Res> implements $StatesCopyWith<$Res> {
  factory _$StatesCopyWith(_States value, $Res Function(_States) _then) = __$StatesCopyWithImpl;
@override @useResult
$Res call({
 dynamic today, dynamic pre, dynamic delay_30, dynamic calls_delay_30_one, dynamic calls_delay_30_two, dynamic calls_delay_30_three, dynamic delay_60, dynamic delay_90, dynamic call_payment
});




}
/// @nodoc
class __$StatesCopyWithImpl<$Res>
    implements _$StatesCopyWith<$Res> {
  __$StatesCopyWithImpl(this._self, this._then);

  final _States _self;
  final $Res Function(_States) _then;

/// Create a copy of States
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = freezed,Object? pre = freezed,Object? delay_30 = freezed,Object? calls_delay_30_one = freezed,Object? calls_delay_30_two = freezed,Object? calls_delay_30_three = freezed,Object? delay_60 = freezed,Object? delay_90 = freezed,Object? call_payment = freezed,}) {
  return _then(_States(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as dynamic,pre: freezed == pre ? _self.pre : pre // ignore: cast_nullable_to_non_nullable
as dynamic,delay_30: freezed == delay_30 ? _self.delay_30 : delay_30 // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_one: freezed == calls_delay_30_one ? _self.calls_delay_30_one : calls_delay_30_one // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_two: freezed == calls_delay_30_two ? _self.calls_delay_30_two : calls_delay_30_two // ignore: cast_nullable_to_non_nullable
as dynamic,calls_delay_30_three: freezed == calls_delay_30_three ? _self.calls_delay_30_three : calls_delay_30_three // ignore: cast_nullable_to_non_nullable
as dynamic,delay_60: freezed == delay_60 ? _self.delay_60 : delay_60 // ignore: cast_nullable_to_non_nullable
as dynamic,delay_90: freezed == delay_90 ? _self.delay_90 : delay_90 // ignore: cast_nullable_to_non_nullable
as dynamic,call_payment: freezed == call_payment ? _self.call_payment : call_payment // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}


/// @nodoc
mixin _$District {

 int? get id; String? get name; String? get name_ru; String? get name_uzc; String? get code; String? get region_code; dynamic get created_at; dynamic get updated_at; String? get activate_date; dynamic get deactivate_date; String? get isActivate;
/// Create a copy of District
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistrictCopyWith<District> get copyWith => _$DistrictCopyWithImpl<District>(this as District, _$identity);

  /// Serializes this District to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is District&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.name_ru, name_ru) || other.name_ru == name_ru)&&(identical(other.name_uzc, name_uzc) || other.name_uzc == name_uzc)&&(identical(other.code, code) || other.code == code)&&(identical(other.region_code, region_code) || other.region_code == region_code)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&const DeepCollectionEquality().equals(other.updated_at, updated_at)&&(identical(other.activate_date, activate_date) || other.activate_date == activate_date)&&const DeepCollectionEquality().equals(other.deactivate_date, deactivate_date)&&(identical(other.isActivate, isActivate) || other.isActivate == isActivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,name_ru,name_uzc,code,region_code,const DeepCollectionEquality().hash(created_at),const DeepCollectionEquality().hash(updated_at),activate_date,const DeepCollectionEquality().hash(deactivate_date),isActivate);

@override
String toString() {
  return 'District(id: $id, name: $name, name_ru: $name_ru, name_uzc: $name_uzc, code: $code, region_code: $region_code, created_at: $created_at, updated_at: $updated_at, activate_date: $activate_date, deactivate_date: $deactivate_date, isActivate: $isActivate)';
}


}

/// @nodoc
abstract mixin class $DistrictCopyWith<$Res>  {
  factory $DistrictCopyWith(District value, $Res Function(District) _then) = _$DistrictCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? name_ru, String? name_uzc, String? code, String? region_code, dynamic created_at, dynamic updated_at, String? activate_date, dynamic deactivate_date, String? isActivate
});




}
/// @nodoc
class _$DistrictCopyWithImpl<$Res>
    implements $DistrictCopyWith<$Res> {
  _$DistrictCopyWithImpl(this._self, this._then);

  final District _self;
  final $Res Function(District) _then;

/// Create a copy of District
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? name_ru = freezed,Object? name_uzc = freezed,Object? code = freezed,Object? region_code = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? activate_date = freezed,Object? deactivate_date = freezed,Object? isActivate = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,name_ru: freezed == name_ru ? _self.name_ru : name_ru // ignore: cast_nullable_to_non_nullable
as String?,name_uzc: freezed == name_uzc ? _self.name_uzc : name_uzc // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,region_code: freezed == region_code ? _self.region_code : region_code // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as dynamic,activate_date: freezed == activate_date ? _self.activate_date : activate_date // ignore: cast_nullable_to_non_nullable
as String?,deactivate_date: freezed == deactivate_date ? _self.deactivate_date : deactivate_date // ignore: cast_nullable_to_non_nullable
as dynamic,isActivate: freezed == isActivate ? _self.isActivate : isActivate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [District].
extension DistrictPatterns on District {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _District value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _District() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _District value)  $default,){
final _that = this;
switch (_that) {
case _District():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _District value)?  $default,){
final _that = this;
switch (_that) {
case _District() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? name_ru,  String? name_uzc,  String? code,  String? region_code,  dynamic created_at,  dynamic updated_at,  String? activate_date,  dynamic deactivate_date,  String? isActivate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _District() when $default != null:
return $default(_that.id,_that.name,_that.name_ru,_that.name_uzc,_that.code,_that.region_code,_that.created_at,_that.updated_at,_that.activate_date,_that.deactivate_date,_that.isActivate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? name_ru,  String? name_uzc,  String? code,  String? region_code,  dynamic created_at,  dynamic updated_at,  String? activate_date,  dynamic deactivate_date,  String? isActivate)  $default,) {final _that = this;
switch (_that) {
case _District():
return $default(_that.id,_that.name,_that.name_ru,_that.name_uzc,_that.code,_that.region_code,_that.created_at,_that.updated_at,_that.activate_date,_that.deactivate_date,_that.isActivate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? name_ru,  String? name_uzc,  String? code,  String? region_code,  dynamic created_at,  dynamic updated_at,  String? activate_date,  dynamic deactivate_date,  String? isActivate)?  $default,) {final _that = this;
switch (_that) {
case _District() when $default != null:
return $default(_that.id,_that.name,_that.name_ru,_that.name_uzc,_that.code,_that.region_code,_that.created_at,_that.updated_at,_that.activate_date,_that.deactivate_date,_that.isActivate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _District implements District {
  const _District({this.id, this.name, this.name_ru, this.name_uzc, this.code, this.region_code, this.created_at, this.updated_at, this.activate_date, this.deactivate_date, this.isActivate});
  factory _District.fromJson(Map<String, dynamic> json) => _$DistrictFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? name_ru;
@override final  String? name_uzc;
@override final  String? code;
@override final  String? region_code;
@override final  dynamic created_at;
@override final  dynamic updated_at;
@override final  String? activate_date;
@override final  dynamic deactivate_date;
@override final  String? isActivate;

/// Create a copy of District
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistrictCopyWith<_District> get copyWith => __$DistrictCopyWithImpl<_District>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DistrictToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _District&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.name_ru, name_ru) || other.name_ru == name_ru)&&(identical(other.name_uzc, name_uzc) || other.name_uzc == name_uzc)&&(identical(other.code, code) || other.code == code)&&(identical(other.region_code, region_code) || other.region_code == region_code)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&const DeepCollectionEquality().equals(other.updated_at, updated_at)&&(identical(other.activate_date, activate_date) || other.activate_date == activate_date)&&const DeepCollectionEquality().equals(other.deactivate_date, deactivate_date)&&(identical(other.isActivate, isActivate) || other.isActivate == isActivate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,name_ru,name_uzc,code,region_code,const DeepCollectionEquality().hash(created_at),const DeepCollectionEquality().hash(updated_at),activate_date,const DeepCollectionEquality().hash(deactivate_date),isActivate);

@override
String toString() {
  return 'District(id: $id, name: $name, name_ru: $name_ru, name_uzc: $name_uzc, code: $code, region_code: $region_code, created_at: $created_at, updated_at: $updated_at, activate_date: $activate_date, deactivate_date: $deactivate_date, isActivate: $isActivate)';
}


}

/// @nodoc
abstract mixin class _$DistrictCopyWith<$Res> implements $DistrictCopyWith<$Res> {
  factory _$DistrictCopyWith(_District value, $Res Function(_District) _then) = __$DistrictCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? name_ru, String? name_uzc, String? code, String? region_code, dynamic created_at, dynamic updated_at, String? activate_date, dynamic deactivate_date, String? isActivate
});




}
/// @nodoc
class __$DistrictCopyWithImpl<$Res>
    implements _$DistrictCopyWith<$Res> {
  __$DistrictCopyWithImpl(this._self, this._then);

  final _District _self;
  final $Res Function(_District) _then;

/// Create a copy of District
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? name_ru = freezed,Object? name_uzc = freezed,Object? code = freezed,Object? region_code = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? activate_date = freezed,Object? deactivate_date = freezed,Object? isActivate = freezed,}) {
  return _then(_District(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,name_ru: freezed == name_ru ? _self.name_ru : name_ru // ignore: cast_nullable_to_non_nullable
as String?,name_uzc: freezed == name_uzc ? _self.name_uzc : name_uzc // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,region_code: freezed == region_code ? _self.region_code : region_code // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as dynamic,activate_date: freezed == activate_date ? _self.activate_date : activate_date // ignore: cast_nullable_to_non_nullable
as String?,deactivate_date: freezed == deactivate_date ? _self.deactivate_date : deactivate_date // ignore: cast_nullable_to_non_nullable
as dynamic,isActivate: freezed == isActivate ? _self.isActivate : isActivate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Region {

 int? get id; String? get name; String? get name_ru; dynamic get created_at; dynamic get updated_at; String? get code; dynamic get is_active; dynamic get active_date;
/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegionCopyWith<Region> get copyWith => _$RegionCopyWithImpl<Region>(this as Region, _$identity);

  /// Serializes this Region to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Region&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.name_ru, name_ru) || other.name_ru == name_ru)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&const DeepCollectionEquality().equals(other.updated_at, updated_at)&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.is_active, is_active)&&const DeepCollectionEquality().equals(other.active_date, active_date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,name_ru,const DeepCollectionEquality().hash(created_at),const DeepCollectionEquality().hash(updated_at),code,const DeepCollectionEquality().hash(is_active),const DeepCollectionEquality().hash(active_date));

@override
String toString() {
  return 'Region(id: $id, name: $name, name_ru: $name_ru, created_at: $created_at, updated_at: $updated_at, code: $code, is_active: $is_active, active_date: $active_date)';
}


}

/// @nodoc
abstract mixin class $RegionCopyWith<$Res>  {
  factory $RegionCopyWith(Region value, $Res Function(Region) _then) = _$RegionCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? name_ru, dynamic created_at, dynamic updated_at, String? code, dynamic is_active, dynamic active_date
});




}
/// @nodoc
class _$RegionCopyWithImpl<$Res>
    implements $RegionCopyWith<$Res> {
  _$RegionCopyWithImpl(this._self, this._then);

  final Region _self;
  final $Res Function(Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? name_ru = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? code = freezed,Object? is_active = freezed,Object? active_date = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,name_ru: freezed == name_ru ? _self.name_ru : name_ru // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as dynamic,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,is_active: freezed == is_active ? _self.is_active : is_active // ignore: cast_nullable_to_non_nullable
as dynamic,active_date: freezed == active_date ? _self.active_date : active_date // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}

}


/// Adds pattern-matching-related methods to [Region].
extension RegionPatterns on Region {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Region value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Region() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Region value)  $default,){
final _that = this;
switch (_that) {
case _Region():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Region value)?  $default,){
final _that = this;
switch (_that) {
case _Region() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? name_ru,  dynamic created_at,  dynamic updated_at,  String? code,  dynamic is_active,  dynamic active_date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.id,_that.name,_that.name_ru,_that.created_at,_that.updated_at,_that.code,_that.is_active,_that.active_date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? name_ru,  dynamic created_at,  dynamic updated_at,  String? code,  dynamic is_active,  dynamic active_date)  $default,) {final _that = this;
switch (_that) {
case _Region():
return $default(_that.id,_that.name,_that.name_ru,_that.created_at,_that.updated_at,_that.code,_that.is_active,_that.active_date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? name_ru,  dynamic created_at,  dynamic updated_at,  String? code,  dynamic is_active,  dynamic active_date)?  $default,) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.id,_that.name,_that.name_ru,_that.created_at,_that.updated_at,_that.code,_that.is_active,_that.active_date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Region implements Region {
  const _Region({this.id, this.name, this.name_ru, this.created_at, this.updated_at, this.code, this.is_active, this.active_date});
  factory _Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? name_ru;
@override final  dynamic created_at;
@override final  dynamic updated_at;
@override final  String? code;
@override final  dynamic is_active;
@override final  dynamic active_date;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegionCopyWith<_Region> get copyWith => __$RegionCopyWithImpl<_Region>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Region&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.name_ru, name_ru) || other.name_ru == name_ru)&&const DeepCollectionEquality().equals(other.created_at, created_at)&&const DeepCollectionEquality().equals(other.updated_at, updated_at)&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.is_active, is_active)&&const DeepCollectionEquality().equals(other.active_date, active_date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,name_ru,const DeepCollectionEquality().hash(created_at),const DeepCollectionEquality().hash(updated_at),code,const DeepCollectionEquality().hash(is_active),const DeepCollectionEquality().hash(active_date));

@override
String toString() {
  return 'Region(id: $id, name: $name, name_ru: $name_ru, created_at: $created_at, updated_at: $updated_at, code: $code, is_active: $is_active, active_date: $active_date)';
}


}

/// @nodoc
abstract mixin class _$RegionCopyWith<$Res> implements $RegionCopyWith<$Res> {
  factory _$RegionCopyWith(_Region value, $Res Function(_Region) _then) = __$RegionCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? name_ru, dynamic created_at, dynamic updated_at, String? code, dynamic is_active, dynamic active_date
});




}
/// @nodoc
class __$RegionCopyWithImpl<$Res>
    implements _$RegionCopyWith<$Res> {
  __$RegionCopyWithImpl(this._self, this._then);

  final _Region _self;
  final $Res Function(_Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? name_ru = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? code = freezed,Object? is_active = freezed,Object? active_date = freezed,}) {
  return _then(_Region(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,name_ru: freezed == name_ru ? _self.name_ru : name_ru // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as dynamic,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as dynamic,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,is_active: freezed == is_active ? _self.is_active : is_active // ignore: cast_nullable_to_non_nullable
as dynamic,active_date: freezed == active_date ? _self.active_date : active_date // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}

// dart format on
