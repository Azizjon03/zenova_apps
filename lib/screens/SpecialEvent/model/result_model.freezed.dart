// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'result_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResultModel {

@JsonKey(name: 'result') List<Data>? get data;
/// Create a copy of ResultModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultModelCopyWith<ResultModel> get copyWith => _$ResultModelCopyWithImpl<ResultModel>(this as ResultModel, _$identity);

  /// Serializes this ResultModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultModel&&const DeepCollectionEquality().equals(other.data, data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(data));

@override
String toString() {
  return 'ResultModel(data: $data)';
}


}

/// @nodoc
abstract mixin class $ResultModelCopyWith<$Res>  {
  factory $ResultModelCopyWith(ResultModel value, $Res Function(ResultModel) _then) = _$ResultModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'result') List<Data>? data
});




}
/// @nodoc
class _$ResultModelCopyWithImpl<$Res>
    implements $ResultModelCopyWith<$Res> {
  _$ResultModelCopyWithImpl(this._self, this._then);

  final ResultModel _self;
  final $Res Function(ResultModel) _then;

/// Create a copy of ResultModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(_self.copyWith(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<Data>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ResultModel].
extension ResultModelPatterns on ResultModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResultModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResultModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResultModel value)  $default,){
final _that = this;
switch (_that) {
case _ResultModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResultModel value)?  $default,){
final _that = this;
switch (_that) {
case _ResultModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'result')  List<Data>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResultModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'result')  List<Data>? data)  $default,) {final _that = this;
switch (_that) {
case _ResultModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'result')  List<Data>? data)?  $default,) {final _that = this;
switch (_that) {
case _ResultModel() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResultModel implements ResultModel {
  const _ResultModel({@JsonKey(name: 'result') final  List<Data>? data}): _data = data;
  factory _ResultModel.fromJson(Map<String, dynamic> json) => _$ResultModelFromJson(json);

 final  List<Data>? _data;
@override@JsonKey(name: 'result') List<Data>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ResultModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResultModelCopyWith<_ResultModel> get copyWith => __$ResultModelCopyWithImpl<_ResultModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResultModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResultModel&&const DeepCollectionEquality().equals(other._data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));

@override
String toString() {
  return 'ResultModel(data: $data)';
}


}

/// @nodoc
abstract mixin class _$ResultModelCopyWith<$Res> implements $ResultModelCopyWith<$Res> {
  factory _$ResultModelCopyWith(_ResultModel value, $Res Function(_ResultModel) _then) = __$ResultModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'result') List<Data>? data
});




}
/// @nodoc
class __$ResultModelCopyWithImpl<$Res>
    implements _$ResultModelCopyWith<$Res> {
  __$ResultModelCopyWithImpl(this._self, this._then);

  final _ResultModel _self;
  final $Res Function(_ResultModel) _then;

/// Create a copy of ResultModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_ResultModel(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<Data>?,
  ));
}


}


/// @nodoc
mixin _$Data {

 int? get id;@JsonKey(name: 'name') String? get name;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'origin') String? get origin;@JsonKey(name: 'deleted_at') dynamic get deleted_at;@JsonKey(name: 'created_at') String? get created_at;@JsonKey(name: 'updated_at') String? get updated_at;@JsonKey(name: 'translations') List<Translations>? get translations;
/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataCopyWith<Data> get copyWith => _$DataCopyWithImpl<Data>(this as Data, _$identity);

  /// Serializes this Data to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Data&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.origin, origin) || other.origin == origin)&&const DeepCollectionEquality().equals(other.deleted_at, deleted_at)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&const DeepCollectionEquality().equals(other.translations, translations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,origin,const DeepCollectionEquality().hash(deleted_at),created_at,updated_at,const DeepCollectionEquality().hash(translations));

@override
String toString() {
  return 'Data(id: $id, name: $name, description: $description, origin: $origin, deleted_at: $deleted_at, created_at: $created_at, updated_at: $updated_at, translations: $translations)';
}


}

/// @nodoc
abstract mixin class $DataCopyWith<$Res>  {
  factory $DataCopyWith(Data value, $Res Function(Data) _then) = _$DataCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? name,@JsonKey(name: 'description') String? description,@JsonKey(name: 'origin') String? origin,@JsonKey(name: 'deleted_at') dynamic deleted_at,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at,@JsonKey(name: 'translations') List<Translations>? translations
});




}
/// @nodoc
class _$DataCopyWithImpl<$Res>
    implements $DataCopyWith<$Res> {
  _$DataCopyWithImpl(this._self, this._then);

  final Data _self;
  final $Res Function(Data) _then;

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? origin = freezed,Object? deleted_at = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? translations = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,deleted_at: freezed == deleted_at ? _self.deleted_at : deleted_at // ignore: cast_nullable_to_non_nullable
as dynamic,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,translations: freezed == translations ? _self.translations : translations // ignore: cast_nullable_to_non_nullable
as List<Translations>?,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'origin')  String? origin, @JsonKey(name: 'deleted_at')  dynamic deleted_at, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'translations')  List<Translations>? translations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Data() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.origin,_that.deleted_at,_that.created_at,_that.updated_at,_that.translations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'origin')  String? origin, @JsonKey(name: 'deleted_at')  dynamic deleted_at, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'translations')  List<Translations>? translations)  $default,) {final _that = this;
switch (_that) {
case _Data():
return $default(_that.id,_that.name,_that.description,_that.origin,_that.deleted_at,_that.created_at,_that.updated_at,_that.translations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'origin')  String? origin, @JsonKey(name: 'deleted_at')  dynamic deleted_at, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at, @JsonKey(name: 'translations')  List<Translations>? translations)?  $default,) {final _that = this;
switch (_that) {
case _Data() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.origin,_that.deleted_at,_that.created_at,_that.updated_at,_that.translations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Data implements Data {
  const _Data({this.id, @JsonKey(name: 'name') this.name, @JsonKey(name: 'description') this.description, @JsonKey(name: 'origin') this.origin, @JsonKey(name: 'deleted_at') this.deleted_at, @JsonKey(name: 'created_at') this.created_at, @JsonKey(name: 'updated_at') this.updated_at, @JsonKey(name: 'translations') final  List<Translations>? translations}): _translations = translations;
  factory _Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'name') final  String? name;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'origin') final  String? origin;
@override@JsonKey(name: 'deleted_at') final  dynamic deleted_at;
@override@JsonKey(name: 'created_at') final  String? created_at;
@override@JsonKey(name: 'updated_at') final  String? updated_at;
 final  List<Translations>? _translations;
@override@JsonKey(name: 'translations') List<Translations>? get translations {
  final value = _translations;
  if (value == null) return null;
  if (_translations is EqualUnmodifiableListView) return _translations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Data&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.origin, origin) || other.origin == origin)&&const DeepCollectionEquality().equals(other.deleted_at, deleted_at)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at)&&const DeepCollectionEquality().equals(other._translations, _translations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,origin,const DeepCollectionEquality().hash(deleted_at),created_at,updated_at,const DeepCollectionEquality().hash(_translations));

@override
String toString() {
  return 'Data(id: $id, name: $name, description: $description, origin: $origin, deleted_at: $deleted_at, created_at: $created_at, updated_at: $updated_at, translations: $translations)';
}


}

/// @nodoc
abstract mixin class _$DataCopyWith<$Res> implements $DataCopyWith<$Res> {
  factory _$DataCopyWith(_Data value, $Res Function(_Data) _then) = __$DataCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? name,@JsonKey(name: 'description') String? description,@JsonKey(name: 'origin') String? origin,@JsonKey(name: 'deleted_at') dynamic deleted_at,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at,@JsonKey(name: 'translations') List<Translations>? translations
});




}
/// @nodoc
class __$DataCopyWithImpl<$Res>
    implements _$DataCopyWith<$Res> {
  __$DataCopyWithImpl(this._self, this._then);

  final _Data _self;
  final $Res Function(_Data) _then;

/// Create a copy of Data
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? origin = freezed,Object? deleted_at = freezed,Object? created_at = freezed,Object? updated_at = freezed,Object? translations = freezed,}) {
  return _then(_Data(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,deleted_at: freezed == deleted_at ? _self.deleted_at : deleted_at // ignore: cast_nullable_to_non_nullable
as dynamic,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,translations: freezed == translations ? _self._translations : translations // ignore: cast_nullable_to_non_nullable
as List<Translations>?,
  ));
}


}


/// @nodoc
mixin _$Translations {

 int? get id;@JsonKey(name: 'task_type_id') int? get task_type_id;@JsonKey(name: 'locale') String? get locale;@JsonKey(name: 'description') String? get description;@JsonKey(name: 'created_at') String? get created_at;@JsonKey(name: 'updated_at') String? get updated_at;
/// Create a copy of Translations
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationsCopyWith<Translations> get copyWith => _$TranslationsCopyWithImpl<Translations>(this as Translations, _$identity);

  /// Serializes this Translations to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Translations&&(identical(other.id, id) || other.id == id)&&(identical(other.task_type_id, task_type_id) || other.task_type_id == task_type_id)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.description, description) || other.description == description)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,task_type_id,locale,description,created_at,updated_at);

@override
String toString() {
  return 'Translations(id: $id, task_type_id: $task_type_id, locale: $locale, description: $description, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $TranslationsCopyWith<$Res>  {
  factory $TranslationsCopyWith(Translations value, $Res Function(Translations) _then) = _$TranslationsCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'task_type_id') int? task_type_id,@JsonKey(name: 'locale') String? locale,@JsonKey(name: 'description') String? description,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at
});




}
/// @nodoc
class _$TranslationsCopyWithImpl<$Res>
    implements $TranslationsCopyWith<$Res> {
  _$TranslationsCopyWithImpl(this._self, this._then);

  final Translations _self;
  final $Res Function(Translations) _then;

/// Create a copy of Translations
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? task_type_id = freezed,Object? locale = freezed,Object? description = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,task_type_id: freezed == task_type_id ? _self.task_type_id : task_type_id // ignore: cast_nullable_to_non_nullable
as int?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Translations].
extension TranslationsPatterns on Translations {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Translations value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Translations() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Translations value)  $default,){
final _that = this;
switch (_that) {
case _Translations():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Translations value)?  $default,){
final _that = this;
switch (_that) {
case _Translations() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'task_type_id')  int? task_type_id, @JsonKey(name: 'locale')  String? locale, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Translations() when $default != null:
return $default(_that.id,_that.task_type_id,_that.locale,_that.description,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'task_type_id')  int? task_type_id, @JsonKey(name: 'locale')  String? locale, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at)  $default,) {final _that = this;
switch (_that) {
case _Translations():
return $default(_that.id,_that.task_type_id,_that.locale,_that.description,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'task_type_id')  int? task_type_id, @JsonKey(name: 'locale')  String? locale, @JsonKey(name: 'description')  String? description, @JsonKey(name: 'created_at')  String? created_at, @JsonKey(name: 'updated_at')  String? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _Translations() when $default != null:
return $default(_that.id,_that.task_type_id,_that.locale,_that.description,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Translations implements Translations {
  const _Translations({this.id, @JsonKey(name: 'task_type_id') this.task_type_id, @JsonKey(name: 'locale') this.locale, @JsonKey(name: 'description') this.description, @JsonKey(name: 'created_at') this.created_at, @JsonKey(name: 'updated_at') this.updated_at});
  factory _Translations.fromJson(Map<String, dynamic> json) => _$TranslationsFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'task_type_id') final  int? task_type_id;
@override@JsonKey(name: 'locale') final  String? locale;
@override@JsonKey(name: 'description') final  String? description;
@override@JsonKey(name: 'created_at') final  String? created_at;
@override@JsonKey(name: 'updated_at') final  String? updated_at;

/// Create a copy of Translations
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TranslationsCopyWith<_Translations> get copyWith => __$TranslationsCopyWithImpl<_Translations>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TranslationsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Translations&&(identical(other.id, id) || other.id == id)&&(identical(other.task_type_id, task_type_id) || other.task_type_id == task_type_id)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.description, description) || other.description == description)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,task_type_id,locale,description,created_at,updated_at);

@override
String toString() {
  return 'Translations(id: $id, task_type_id: $task_type_id, locale: $locale, description: $description, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$TranslationsCopyWith<$Res> implements $TranslationsCopyWith<$Res> {
  factory _$TranslationsCopyWith(_Translations value, $Res Function(_Translations) _then) = __$TranslationsCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'task_type_id') int? task_type_id,@JsonKey(name: 'locale') String? locale,@JsonKey(name: 'description') String? description,@JsonKey(name: 'created_at') String? created_at,@JsonKey(name: 'updated_at') String? updated_at
});




}
/// @nodoc
class __$TranslationsCopyWithImpl<$Res>
    implements _$TranslationsCopyWith<$Res> {
  __$TranslationsCopyWithImpl(this._self, this._then);

  final _Translations _self;
  final $Res Function(_Translations) _then;

/// Create a copy of Translations
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? task_type_id = freezed,Object? locale = freezed,Object? description = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_Translations(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,task_type_id: freezed == task_type_id ? _self.task_type_id : task_type_id // ignore: cast_nullable_to_non_nullable
as int?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as String?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
