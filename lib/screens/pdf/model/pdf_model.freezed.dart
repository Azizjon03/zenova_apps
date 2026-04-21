// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pdf_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PdfModel {

@JsonKey(name: 'id') int? get id;@JsonKey(name: 'end_date') String? get end_date;@JsonKey(name: 'is_activ') int? get is_activ;@JsonKey(name: 'uid') String? get uid;@JsonKey(name: 'company') Company? get company;
/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfModelCopyWith<PdfModel> get copyWith => _$PdfModelCopyWithImpl<PdfModel>(this as PdfModel, _$identity);

  /// Serializes this PdfModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfModel&&(identical(other.id, id) || other.id == id)&&(identical(other.end_date, end_date) || other.end_date == end_date)&&(identical(other.is_activ, is_activ) || other.is_activ == is_activ)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.company, company) || other.company == company));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,end_date,is_activ,uid,company);

@override
String toString() {
  return 'PdfModel(id: $id, end_date: $end_date, is_activ: $is_activ, uid: $uid, company: $company)';
}


}

/// @nodoc
abstract mixin class $PdfModelCopyWith<$Res>  {
  factory $PdfModelCopyWith(PdfModel value, $Res Function(PdfModel) _then) = _$PdfModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'end_date') String? end_date,@JsonKey(name: 'is_activ') int? is_activ,@JsonKey(name: 'uid') String? uid,@JsonKey(name: 'company') Company? company
});


$CompanyCopyWith<$Res>? get company;

}
/// @nodoc
class _$PdfModelCopyWithImpl<$Res>
    implements $PdfModelCopyWith<$Res> {
  _$PdfModelCopyWithImpl(this._self, this._then);

  final PdfModel _self;
  final $Res Function(PdfModel) _then;

/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? end_date = freezed,Object? is_activ = freezed,Object? uid = freezed,Object? company = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,is_activ: freezed == is_activ ? _self.is_activ : is_activ // ignore: cast_nullable_to_non_nullable
as int?,uid: freezed == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as Company?,
  ));
}
/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanyCopyWith<$Res>? get company {
    if (_self.company == null) {
    return null;
  }

  return $CompanyCopyWith<$Res>(_self.company!, (value) {
    return _then(_self.copyWith(company: value));
  });
}
}


/// Adds pattern-matching-related methods to [PdfModel].
extension PdfModelPatterns on PdfModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfModel value)  $default,){
final _that = this;
switch (_that) {
case _PdfModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfModel value)?  $default,){
final _that = this;
switch (_that) {
case _PdfModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'end_date')  String? end_date, @JsonKey(name: 'is_activ')  int? is_activ, @JsonKey(name: 'uid')  String? uid, @JsonKey(name: 'company')  Company? company)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfModel() when $default != null:
return $default(_that.id,_that.end_date,_that.is_activ,_that.uid,_that.company);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'end_date')  String? end_date, @JsonKey(name: 'is_activ')  int? is_activ, @JsonKey(name: 'uid')  String? uid, @JsonKey(name: 'company')  Company? company)  $default,) {final _that = this;
switch (_that) {
case _PdfModel():
return $default(_that.id,_that.end_date,_that.is_activ,_that.uid,_that.company);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'end_date')  String? end_date, @JsonKey(name: 'is_activ')  int? is_activ, @JsonKey(name: 'uid')  String? uid, @JsonKey(name: 'company')  Company? company)?  $default,) {final _that = this;
switch (_that) {
case _PdfModel() when $default != null:
return $default(_that.id,_that.end_date,_that.is_activ,_that.uid,_that.company);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfModel implements PdfModel {
  const _PdfModel({@JsonKey(name: 'id') this.id, @JsonKey(name: 'end_date') this.end_date, @JsonKey(name: 'is_activ') this.is_activ, @JsonKey(name: 'uid') this.uid, @JsonKey(name: 'company') this.company});
  factory _PdfModel.fromJson(Map<String, dynamic> json) => _$PdfModelFromJson(json);

@override@JsonKey(name: 'id') final  int? id;
@override@JsonKey(name: 'end_date') final  String? end_date;
@override@JsonKey(name: 'is_activ') final  int? is_activ;
@override@JsonKey(name: 'uid') final  String? uid;
@override@JsonKey(name: 'company') final  Company? company;

/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfModelCopyWith<_PdfModel> get copyWith => __$PdfModelCopyWithImpl<_PdfModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfModel&&(identical(other.id, id) || other.id == id)&&(identical(other.end_date, end_date) || other.end_date == end_date)&&(identical(other.is_activ, is_activ) || other.is_activ == is_activ)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.company, company) || other.company == company));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,end_date,is_activ,uid,company);

@override
String toString() {
  return 'PdfModel(id: $id, end_date: $end_date, is_activ: $is_activ, uid: $uid, company: $company)';
}


}

/// @nodoc
abstract mixin class _$PdfModelCopyWith<$Res> implements $PdfModelCopyWith<$Res> {
  factory _$PdfModelCopyWith(_PdfModel value, $Res Function(_PdfModel) _then) = __$PdfModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'end_date') String? end_date,@JsonKey(name: 'is_activ') int? is_activ,@JsonKey(name: 'uid') String? uid,@JsonKey(name: 'company') Company? company
});


@override $CompanyCopyWith<$Res>? get company;

}
/// @nodoc
class __$PdfModelCopyWithImpl<$Res>
    implements _$PdfModelCopyWith<$Res> {
  __$PdfModelCopyWithImpl(this._self, this._then);

  final _PdfModel _self;
  final $Res Function(_PdfModel) _then;

/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? end_date = freezed,Object? is_activ = freezed,Object? uid = freezed,Object? company = freezed,}) {
  return _then(_PdfModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,is_activ: freezed == is_activ ? _self.is_activ : is_activ // ignore: cast_nullable_to_non_nullable
as int?,uid: freezed == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as Company?,
  ));
}

/// Create a copy of PdfModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompanyCopyWith<$Res>? get company {
    if (_self.company == null) {
    return null;
  }

  return $CompanyCopyWith<$Res>(_self.company!, (value) {
    return _then(_self.copyWith(company: value));
  });
}
}


/// @nodoc
mixin _$Company {

@JsonKey(name: 'id') int? get id;@JsonKey(name: 'name') String? get end_date;
/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyCopyWith<Company> get copyWith => _$CompanyCopyWithImpl<Company>(this as Company, _$identity);

  /// Serializes this Company to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Company&&(identical(other.id, id) || other.id == id)&&(identical(other.end_date, end_date) || other.end_date == end_date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,end_date);

@override
String toString() {
  return 'Company(id: $id, end_date: $end_date)';
}


}

/// @nodoc
abstract mixin class $CompanyCopyWith<$Res>  {
  factory $CompanyCopyWith(Company value, $Res Function(Company) _then) = _$CompanyCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'name') String? end_date
});




}
/// @nodoc
class _$CompanyCopyWithImpl<$Res>
    implements $CompanyCopyWith<$Res> {
  _$CompanyCopyWithImpl(this._self, this._then);

  final Company _self;
  final $Res Function(Company) _then;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? end_date = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Company].
extension CompanyPatterns on Company {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Company value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Company() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Company value)  $default,){
final _that = this;
switch (_that) {
case _Company():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Company value)?  $default,){
final _that = this;
switch (_that) {
case _Company() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'name')  String? end_date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that.id,_that.end_date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'name')  String? end_date)  $default,) {final _that = this;
switch (_that) {
case _Company():
return $default(_that.id,_that.end_date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')  int? id, @JsonKey(name: 'name')  String? end_date)?  $default,) {final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that.id,_that.end_date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Company implements Company {
  const _Company({@JsonKey(name: 'id') this.id, @JsonKey(name: 'name') this.end_date});
  factory _Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);

@override@JsonKey(name: 'id') final  int? id;
@override@JsonKey(name: 'name') final  String? end_date;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyCopyWith<_Company> get copyWith => __$CompanyCopyWithImpl<_Company>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Company&&(identical(other.id, id) || other.id == id)&&(identical(other.end_date, end_date) || other.end_date == end_date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,end_date);

@override
String toString() {
  return 'Company(id: $id, end_date: $end_date)';
}


}

/// @nodoc
abstract mixin class _$CompanyCopyWith<$Res> implements $CompanyCopyWith<$Res> {
  factory _$CompanyCopyWith(_Company value, $Res Function(_Company) _then) = __$CompanyCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id') int? id,@JsonKey(name: 'name') String? end_date
});




}
/// @nodoc
class __$CompanyCopyWithImpl<$Res>
    implements _$CompanyCopyWith<$Res> {
  __$CompanyCopyWithImpl(this._self, this._then);

  final _Company _self;
  final $Res Function(_Company) _then;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? end_date = freezed,}) {
  return _then(_Company(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,end_date: freezed == end_date ? _self.end_date : end_date // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
