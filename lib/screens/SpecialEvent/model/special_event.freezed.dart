// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'special_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SpecialEventModel {

@JsonKey(name: 'accepted_count') int? get acceptedCount;@JsonKey(name: 'rejected_count') int? get rejectedCount;@JsonKey(name: 'all') int? get allCount;@JsonKey(name: 'result') List<DataModel>? get items;
/// Create a copy of SpecialEventModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpecialEventModelCopyWith<SpecialEventModel> get copyWith => _$SpecialEventModelCopyWithImpl<SpecialEventModel>(this as SpecialEventModel, _$identity);

  /// Serializes this SpecialEventModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpecialEventModel&&(identical(other.acceptedCount, acceptedCount) || other.acceptedCount == acceptedCount)&&(identical(other.rejectedCount, rejectedCount) || other.rejectedCount == rejectedCount)&&(identical(other.allCount, allCount) || other.allCount == allCount)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,acceptedCount,rejectedCount,allCount,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'SpecialEventModel(acceptedCount: $acceptedCount, rejectedCount: $rejectedCount, allCount: $allCount, items: $items)';
}


}

/// @nodoc
abstract mixin class $SpecialEventModelCopyWith<$Res>  {
  factory $SpecialEventModelCopyWith(SpecialEventModel value, $Res Function(SpecialEventModel) _then) = _$SpecialEventModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'accepted_count') int? acceptedCount,@JsonKey(name: 'rejected_count') int? rejectedCount,@JsonKey(name: 'all') int? allCount,@JsonKey(name: 'result') List<DataModel>? items
});




}
/// @nodoc
class _$SpecialEventModelCopyWithImpl<$Res>
    implements $SpecialEventModelCopyWith<$Res> {
  _$SpecialEventModelCopyWithImpl(this._self, this._then);

  final SpecialEventModel _self;
  final $Res Function(SpecialEventModel) _then;

/// Create a copy of SpecialEventModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? acceptedCount = freezed,Object? rejectedCount = freezed,Object? allCount = freezed,Object? items = freezed,}) {
  return _then(_self.copyWith(
acceptedCount: freezed == acceptedCount ? _self.acceptedCount : acceptedCount // ignore: cast_nullable_to_non_nullable
as int?,rejectedCount: freezed == rejectedCount ? _self.rejectedCount : rejectedCount // ignore: cast_nullable_to_non_nullable
as int?,allCount: freezed == allCount ? _self.allCount : allCount // ignore: cast_nullable_to_non_nullable
as int?,items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<DataModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [SpecialEventModel].
extension SpecialEventModelPatterns on SpecialEventModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpecialEventModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpecialEventModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpecialEventModel value)  $default,){
final _that = this;
switch (_that) {
case _SpecialEventModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpecialEventModel value)?  $default,){
final _that = this;
switch (_that) {
case _SpecialEventModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'accepted_count')  int? acceptedCount, @JsonKey(name: 'rejected_count')  int? rejectedCount, @JsonKey(name: 'all')  int? allCount, @JsonKey(name: 'result')  List<DataModel>? items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpecialEventModel() when $default != null:
return $default(_that.acceptedCount,_that.rejectedCount,_that.allCount,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'accepted_count')  int? acceptedCount, @JsonKey(name: 'rejected_count')  int? rejectedCount, @JsonKey(name: 'all')  int? allCount, @JsonKey(name: 'result')  List<DataModel>? items)  $default,) {final _that = this;
switch (_that) {
case _SpecialEventModel():
return $default(_that.acceptedCount,_that.rejectedCount,_that.allCount,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'accepted_count')  int? acceptedCount, @JsonKey(name: 'rejected_count')  int? rejectedCount, @JsonKey(name: 'all')  int? allCount, @JsonKey(name: 'result')  List<DataModel>? items)?  $default,) {final _that = this;
switch (_that) {
case _SpecialEventModel() when $default != null:
return $default(_that.acceptedCount,_that.rejectedCount,_that.allCount,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpecialEventModel implements SpecialEventModel {
  const _SpecialEventModel({@JsonKey(name: 'accepted_count') this.acceptedCount, @JsonKey(name: 'rejected_count') this.rejectedCount, @JsonKey(name: 'all') this.allCount, @JsonKey(name: 'result') final  List<DataModel>? items}): _items = items;
  factory _SpecialEventModel.fromJson(Map<String, dynamic> json) => _$SpecialEventModelFromJson(json);

@override@JsonKey(name: 'accepted_count') final  int? acceptedCount;
@override@JsonKey(name: 'rejected_count') final  int? rejectedCount;
@override@JsonKey(name: 'all') final  int? allCount;
 final  List<DataModel>? _items;
@override@JsonKey(name: 'result') List<DataModel>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of SpecialEventModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpecialEventModelCopyWith<_SpecialEventModel> get copyWith => __$SpecialEventModelCopyWithImpl<_SpecialEventModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpecialEventModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpecialEventModel&&(identical(other.acceptedCount, acceptedCount) || other.acceptedCount == acceptedCount)&&(identical(other.rejectedCount, rejectedCount) || other.rejectedCount == rejectedCount)&&(identical(other.allCount, allCount) || other.allCount == allCount)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,acceptedCount,rejectedCount,allCount,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'SpecialEventModel(acceptedCount: $acceptedCount, rejectedCount: $rejectedCount, allCount: $allCount, items: $items)';
}


}

/// @nodoc
abstract mixin class _$SpecialEventModelCopyWith<$Res> implements $SpecialEventModelCopyWith<$Res> {
  factory _$SpecialEventModelCopyWith(_SpecialEventModel value, $Res Function(_SpecialEventModel) _then) = __$SpecialEventModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'accepted_count') int? acceptedCount,@JsonKey(name: 'rejected_count') int? rejectedCount,@JsonKey(name: 'all') int? allCount,@JsonKey(name: 'result') List<DataModel>? items
});




}
/// @nodoc
class __$SpecialEventModelCopyWithImpl<$Res>
    implements _$SpecialEventModelCopyWith<$Res> {
  __$SpecialEventModelCopyWithImpl(this._self, this._then);

  final _SpecialEventModel _self;
  final $Res Function(_SpecialEventModel) _then;

/// Create a copy of SpecialEventModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? acceptedCount = freezed,Object? rejectedCount = freezed,Object? allCount = freezed,Object? items = freezed,}) {
  return _then(_SpecialEventModel(
acceptedCount: freezed == acceptedCount ? _self.acceptedCount : acceptedCount // ignore: cast_nullable_to_non_nullable
as int?,rejectedCount: freezed == rejectedCount ? _self.rejectedCount : rejectedCount // ignore: cast_nullable_to_non_nullable
as int?,allCount: freezed == allCount ? _self.allCount : allCount // ignore: cast_nullable_to_non_nullable
as int?,items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<DataModel>?,
  ));
}


}


/// @nodoc
mixin _$DataModel {

 int? get id;@JsonKey(name: 'client_id') int? get clientId;@JsonKey(name: 'agent_id') int? get agentId;@JsonKey(name: 'contract_id') int? get contractId;@JsonKey(name: 'is_accepted') int? get isAccepted;@JsonKey(name: 'is_photo') int? get isPhoto;@JsonKey(name: 'is_comment') int? get isComment;@JsonKey(name: 'is_date') int? get isDate;@JsonKey(name: 'is_location') int? get isLocation;@JsonKey(name: 'region_id') String? get regionId;@JsonKey(name: 'district_id') String? get districtId;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'company_id') int? get companyId;@JsonKey(name: 'contract_number') String? get contractNumber;@JsonKey(name: 'start_date') String? get startDate;@JsonKey(name: 'end_date') String? get endDate;@JsonKey(name: 'contract_term') String? get contractTerm;@JsonKey(name: 'monthly_debt') String? get monthlyDebt;@JsonKey(name: 'contract_amount') String? get contractAmount;@JsonKey(name: 'pre_pay') String? get prePay;@JsonKey(name: 'total_paid_amount') String? get totalPaidAmount;@JsonKey(name: 'payment_date') int? get paymentDate;@JsonKey(name: 'balance_amount') String? get balanceAmount;@JsonKey(name: 'current_balance_amount') String? get currentBalanceAmount;@JsonKey(name: 'overdue_amount') String? get overdueAmount;@JsonKey(name: 'partner') String? get partner;@JsonKey(name: 'partner_branch_id') int? get partnerBranchId;@JsonKey(name: 'partner_branch') String? get partnerBranch;@JsonKey(name: 'underwriter') String? get underwriter;@JsonKey(name: 'overdue_stage') String? get overdueStage;@JsonKey(name: 'overdue_time') int? get overdueTime;@JsonKey(name: 'last_payment_time') String? get lastPaymentTime;@JsonKey(name: 'is_debtor') int? get isDebtor;@JsonKey(name: 'is_ended') int? get isEnded;@JsonKey(name: 'contract_status') String? get contractStatus;@JsonKey(name: 'pinfl') String? get pinfl;@JsonKey(name: 'passport_seria') String? get passportSeria;@JsonKey(name: 'full_name') String? get fullName;@JsonKey(name: 'first_name') String? get firstName;@JsonKey(name: 'last_name') String? get lastName;@JsonKey(name: 'middle_name') String? get middleName; int? get sex;@JsonKey(name: 'birth_date') String? get birthDate;@JsonKey(name: 'work_place') String? get workPlace;@JsonKey(name: 'city_code') int? get cityCode;@JsonKey(name: 'address') String? get address;
/// Create a copy of DataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataModelCopyWith<DataModel> get copyWith => _$DataModelCopyWithImpl<DataModel>(this as DataModel, _$identity);

  /// Serializes this DataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.isAccepted, isAccepted) || other.isAccepted == isAccepted)&&(identical(other.isPhoto, isPhoto) || other.isPhoto == isPhoto)&&(identical(other.isComment, isComment) || other.isComment == isComment)&&(identical(other.isDate, isDate) || other.isDate == isDate)&&(identical(other.isLocation, isLocation) || other.isLocation == isLocation)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.contractNumber, contractNumber) || other.contractNumber == contractNumber)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.contractTerm, contractTerm) || other.contractTerm == contractTerm)&&(identical(other.monthlyDebt, monthlyDebt) || other.monthlyDebt == monthlyDebt)&&(identical(other.contractAmount, contractAmount) || other.contractAmount == contractAmount)&&(identical(other.prePay, prePay) || other.prePay == prePay)&&(identical(other.totalPaidAmount, totalPaidAmount) || other.totalPaidAmount == totalPaidAmount)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.balanceAmount, balanceAmount) || other.balanceAmount == balanceAmount)&&(identical(other.currentBalanceAmount, currentBalanceAmount) || other.currentBalanceAmount == currentBalanceAmount)&&(identical(other.overdueAmount, overdueAmount) || other.overdueAmount == overdueAmount)&&(identical(other.partner, partner) || other.partner == partner)&&(identical(other.partnerBranchId, partnerBranchId) || other.partnerBranchId == partnerBranchId)&&(identical(other.partnerBranch, partnerBranch) || other.partnerBranch == partnerBranch)&&(identical(other.underwriter, underwriter) || other.underwriter == underwriter)&&(identical(other.overdueStage, overdueStage) || other.overdueStage == overdueStage)&&(identical(other.overdueTime, overdueTime) || other.overdueTime == overdueTime)&&(identical(other.lastPaymentTime, lastPaymentTime) || other.lastPaymentTime == lastPaymentTime)&&(identical(other.isDebtor, isDebtor) || other.isDebtor == isDebtor)&&(identical(other.isEnded, isEnded) || other.isEnded == isEnded)&&(identical(other.contractStatus, contractStatus) || other.contractStatus == contractStatus)&&(identical(other.pinfl, pinfl) || other.pinfl == pinfl)&&(identical(other.passportSeria, passportSeria) || other.passportSeria == passportSeria)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.middleName, middleName) || other.middleName == middleName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.workPlace, workPlace) || other.workPlace == workPlace)&&(identical(other.cityCode, cityCode) || other.cityCode == cityCode)&&(identical(other.address, address) || other.address == address));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,agentId,contractId,isAccepted,isPhoto,isComment,isDate,isLocation,regionId,districtId,createdAt,updatedAt,companyId,contractNumber,startDate,endDate,contractTerm,monthlyDebt,contractAmount,prePay,totalPaidAmount,paymentDate,balanceAmount,currentBalanceAmount,overdueAmount,partner,partnerBranchId,partnerBranch,underwriter,overdueStage,overdueTime,lastPaymentTime,isDebtor,isEnded,contractStatus,pinfl,passportSeria,fullName,firstName,lastName,middleName,sex,birthDate,workPlace,cityCode,address]);

@override
String toString() {
  return 'DataModel(id: $id, clientId: $clientId, agentId: $agentId, contractId: $contractId, isAccepted: $isAccepted, isPhoto: $isPhoto, isComment: $isComment, isDate: $isDate, isLocation: $isLocation, regionId: $regionId, districtId: $districtId, createdAt: $createdAt, updatedAt: $updatedAt, companyId: $companyId, contractNumber: $contractNumber, startDate: $startDate, endDate: $endDate, contractTerm: $contractTerm, monthlyDebt: $monthlyDebt, contractAmount: $contractAmount, prePay: $prePay, totalPaidAmount: $totalPaidAmount, paymentDate: $paymentDate, balanceAmount: $balanceAmount, currentBalanceAmount: $currentBalanceAmount, overdueAmount: $overdueAmount, partner: $partner, partnerBranchId: $partnerBranchId, partnerBranch: $partnerBranch, underwriter: $underwriter, overdueStage: $overdueStage, overdueTime: $overdueTime, lastPaymentTime: $lastPaymentTime, isDebtor: $isDebtor, isEnded: $isEnded, contractStatus: $contractStatus, pinfl: $pinfl, passportSeria: $passportSeria, fullName: $fullName, firstName: $firstName, lastName: $lastName, middleName: $middleName, sex: $sex, birthDate: $birthDate, workPlace: $workPlace, cityCode: $cityCode, address: $address)';
}


}

/// @nodoc
abstract mixin class $DataModelCopyWith<$Res>  {
  factory $DataModelCopyWith(DataModel value, $Res Function(DataModel) _then) = _$DataModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'client_id') int? clientId,@JsonKey(name: 'agent_id') int? agentId,@JsonKey(name: 'contract_id') int? contractId,@JsonKey(name: 'is_accepted') int? isAccepted,@JsonKey(name: 'is_photo') int? isPhoto,@JsonKey(name: 'is_comment') int? isComment,@JsonKey(name: 'is_date') int? isDate,@JsonKey(name: 'is_location') int? isLocation,@JsonKey(name: 'region_id') String? regionId,@JsonKey(name: 'district_id') String? districtId,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'company_id') int? companyId,@JsonKey(name: 'contract_number') String? contractNumber,@JsonKey(name: 'start_date') String? startDate,@JsonKey(name: 'end_date') String? endDate,@JsonKey(name: 'contract_term') String? contractTerm,@JsonKey(name: 'monthly_debt') String? monthlyDebt,@JsonKey(name: 'contract_amount') String? contractAmount,@JsonKey(name: 'pre_pay') String? prePay,@JsonKey(name: 'total_paid_amount') String? totalPaidAmount,@JsonKey(name: 'payment_date') int? paymentDate,@JsonKey(name: 'balance_amount') String? balanceAmount,@JsonKey(name: 'current_balance_amount') String? currentBalanceAmount,@JsonKey(name: 'overdue_amount') String? overdueAmount,@JsonKey(name: 'partner') String? partner,@JsonKey(name: 'partner_branch_id') int? partnerBranchId,@JsonKey(name: 'partner_branch') String? partnerBranch,@JsonKey(name: 'underwriter') String? underwriter,@JsonKey(name: 'overdue_stage') String? overdueStage,@JsonKey(name: 'overdue_time') int? overdueTime,@JsonKey(name: 'last_payment_time') String? lastPaymentTime,@JsonKey(name: 'is_debtor') int? isDebtor,@JsonKey(name: 'is_ended') int? isEnded,@JsonKey(name: 'contract_status') String? contractStatus,@JsonKey(name: 'pinfl') String? pinfl,@JsonKey(name: 'passport_seria') String? passportSeria,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName,@JsonKey(name: 'middle_name') String? middleName, int? sex,@JsonKey(name: 'birth_date') String? birthDate,@JsonKey(name: 'work_place') String? workPlace,@JsonKey(name: 'city_code') int? cityCode,@JsonKey(name: 'address') String? address
});




}
/// @nodoc
class _$DataModelCopyWithImpl<$Res>
    implements $DataModelCopyWith<$Res> {
  _$DataModelCopyWithImpl(this._self, this._then);

  final DataModel _self;
  final $Res Function(DataModel) _then;

/// Create a copy of DataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? clientId = freezed,Object? agentId = freezed,Object? contractId = freezed,Object? isAccepted = freezed,Object? isPhoto = freezed,Object? isComment = freezed,Object? isDate = freezed,Object? isLocation = freezed,Object? regionId = freezed,Object? districtId = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? companyId = freezed,Object? contractNumber = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? contractTerm = freezed,Object? monthlyDebt = freezed,Object? contractAmount = freezed,Object? prePay = freezed,Object? totalPaidAmount = freezed,Object? paymentDate = freezed,Object? balanceAmount = freezed,Object? currentBalanceAmount = freezed,Object? overdueAmount = freezed,Object? partner = freezed,Object? partnerBranchId = freezed,Object? partnerBranch = freezed,Object? underwriter = freezed,Object? overdueStage = freezed,Object? overdueTime = freezed,Object? lastPaymentTime = freezed,Object? isDebtor = freezed,Object? isEnded = freezed,Object? contractStatus = freezed,Object? pinfl = freezed,Object? passportSeria = freezed,Object? fullName = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? middleName = freezed,Object? sex = freezed,Object? birthDate = freezed,Object? workPlace = freezed,Object? cityCode = freezed,Object? address = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int?,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,contractId: freezed == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as int?,isAccepted: freezed == isAccepted ? _self.isAccepted : isAccepted // ignore: cast_nullable_to_non_nullable
as int?,isPhoto: freezed == isPhoto ? _self.isPhoto : isPhoto // ignore: cast_nullable_to_non_nullable
as int?,isComment: freezed == isComment ? _self.isComment : isComment // ignore: cast_nullable_to_non_nullable
as int?,isDate: freezed == isDate ? _self.isDate : isDate // ignore: cast_nullable_to_non_nullable
as int?,isLocation: freezed == isLocation ? _self.isLocation : isLocation // ignore: cast_nullable_to_non_nullable
as int?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as String?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,companyId: freezed == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as int?,contractNumber: freezed == contractNumber ? _self.contractNumber : contractNumber // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,contractTerm: freezed == contractTerm ? _self.contractTerm : contractTerm // ignore: cast_nullable_to_non_nullable
as String?,monthlyDebt: freezed == monthlyDebt ? _self.monthlyDebt : monthlyDebt // ignore: cast_nullable_to_non_nullable
as String?,contractAmount: freezed == contractAmount ? _self.contractAmount : contractAmount // ignore: cast_nullable_to_non_nullable
as String?,prePay: freezed == prePay ? _self.prePay : prePay // ignore: cast_nullable_to_non_nullable
as String?,totalPaidAmount: freezed == totalPaidAmount ? _self.totalPaidAmount : totalPaidAmount // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as int?,balanceAmount: freezed == balanceAmount ? _self.balanceAmount : balanceAmount // ignore: cast_nullable_to_non_nullable
as String?,currentBalanceAmount: freezed == currentBalanceAmount ? _self.currentBalanceAmount : currentBalanceAmount // ignore: cast_nullable_to_non_nullable
as String?,overdueAmount: freezed == overdueAmount ? _self.overdueAmount : overdueAmount // ignore: cast_nullable_to_non_nullable
as String?,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as String?,partnerBranchId: freezed == partnerBranchId ? _self.partnerBranchId : partnerBranchId // ignore: cast_nullable_to_non_nullable
as int?,partnerBranch: freezed == partnerBranch ? _self.partnerBranch : partnerBranch // ignore: cast_nullable_to_non_nullable
as String?,underwriter: freezed == underwriter ? _self.underwriter : underwriter // ignore: cast_nullable_to_non_nullable
as String?,overdueStage: freezed == overdueStage ? _self.overdueStage : overdueStage // ignore: cast_nullable_to_non_nullable
as String?,overdueTime: freezed == overdueTime ? _self.overdueTime : overdueTime // ignore: cast_nullable_to_non_nullable
as int?,lastPaymentTime: freezed == lastPaymentTime ? _self.lastPaymentTime : lastPaymentTime // ignore: cast_nullable_to_non_nullable
as String?,isDebtor: freezed == isDebtor ? _self.isDebtor : isDebtor // ignore: cast_nullable_to_non_nullable
as int?,isEnded: freezed == isEnded ? _self.isEnded : isEnded // ignore: cast_nullable_to_non_nullable
as int?,contractStatus: freezed == contractStatus ? _self.contractStatus : contractStatus // ignore: cast_nullable_to_non_nullable
as String?,pinfl: freezed == pinfl ? _self.pinfl : pinfl // ignore: cast_nullable_to_non_nullable
as String?,passportSeria: freezed == passportSeria ? _self.passportSeria : passportSeria // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,middleName: freezed == middleName ? _self.middleName : middleName // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as int?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,workPlace: freezed == workPlace ? _self.workPlace : workPlace // ignore: cast_nullable_to_non_nullable
as String?,cityCode: freezed == cityCode ? _self.cityCode : cityCode // ignore: cast_nullable_to_non_nullable
as int?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DataModel].
extension DataModelPatterns on DataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DataModel value)  $default,){
final _that = this;
switch (_that) {
case _DataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DataModel value)?  $default,){
final _that = this;
switch (_that) {
case _DataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'client_id')  int? clientId, @JsonKey(name: 'agent_id')  int? agentId, @JsonKey(name: 'contract_id')  int? contractId, @JsonKey(name: 'is_accepted')  int? isAccepted, @JsonKey(name: 'is_photo')  int? isPhoto, @JsonKey(name: 'is_comment')  int? isComment, @JsonKey(name: 'is_date')  int? isDate, @JsonKey(name: 'is_location')  int? isLocation, @JsonKey(name: 'region_id')  String? regionId, @JsonKey(name: 'district_id')  String? districtId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'company_id')  int? companyId, @JsonKey(name: 'contract_number')  String? contractNumber, @JsonKey(name: 'start_date')  String? startDate, @JsonKey(name: 'end_date')  String? endDate, @JsonKey(name: 'contract_term')  String? contractTerm, @JsonKey(name: 'monthly_debt')  String? monthlyDebt, @JsonKey(name: 'contract_amount')  String? contractAmount, @JsonKey(name: 'pre_pay')  String? prePay, @JsonKey(name: 'total_paid_amount')  String? totalPaidAmount, @JsonKey(name: 'payment_date')  int? paymentDate, @JsonKey(name: 'balance_amount')  String? balanceAmount, @JsonKey(name: 'current_balance_amount')  String? currentBalanceAmount, @JsonKey(name: 'overdue_amount')  String? overdueAmount, @JsonKey(name: 'partner')  String? partner, @JsonKey(name: 'partner_branch_id')  int? partnerBranchId, @JsonKey(name: 'partner_branch')  String? partnerBranch, @JsonKey(name: 'underwriter')  String? underwriter, @JsonKey(name: 'overdue_stage')  String? overdueStage, @JsonKey(name: 'overdue_time')  int? overdueTime, @JsonKey(name: 'last_payment_time')  String? lastPaymentTime, @JsonKey(name: 'is_debtor')  int? isDebtor, @JsonKey(name: 'is_ended')  int? isEnded, @JsonKey(name: 'contract_status')  String? contractStatus, @JsonKey(name: 'pinfl')  String? pinfl, @JsonKey(name: 'passport_seria')  String? passportSeria, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'middle_name')  String? middleName,  int? sex, @JsonKey(name: 'birth_date')  String? birthDate, @JsonKey(name: 'work_place')  String? workPlace, @JsonKey(name: 'city_code')  int? cityCode, @JsonKey(name: 'address')  String? address)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.agentId,_that.contractId,_that.isAccepted,_that.isPhoto,_that.isComment,_that.isDate,_that.isLocation,_that.regionId,_that.districtId,_that.createdAt,_that.updatedAt,_that.companyId,_that.contractNumber,_that.startDate,_that.endDate,_that.contractTerm,_that.monthlyDebt,_that.contractAmount,_that.prePay,_that.totalPaidAmount,_that.paymentDate,_that.balanceAmount,_that.currentBalanceAmount,_that.overdueAmount,_that.partner,_that.partnerBranchId,_that.partnerBranch,_that.underwriter,_that.overdueStage,_that.overdueTime,_that.lastPaymentTime,_that.isDebtor,_that.isEnded,_that.contractStatus,_that.pinfl,_that.passportSeria,_that.fullName,_that.firstName,_that.lastName,_that.middleName,_that.sex,_that.birthDate,_that.workPlace,_that.cityCode,_that.address);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'client_id')  int? clientId, @JsonKey(name: 'agent_id')  int? agentId, @JsonKey(name: 'contract_id')  int? contractId, @JsonKey(name: 'is_accepted')  int? isAccepted, @JsonKey(name: 'is_photo')  int? isPhoto, @JsonKey(name: 'is_comment')  int? isComment, @JsonKey(name: 'is_date')  int? isDate, @JsonKey(name: 'is_location')  int? isLocation, @JsonKey(name: 'region_id')  String? regionId, @JsonKey(name: 'district_id')  String? districtId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'company_id')  int? companyId, @JsonKey(name: 'contract_number')  String? contractNumber, @JsonKey(name: 'start_date')  String? startDate, @JsonKey(name: 'end_date')  String? endDate, @JsonKey(name: 'contract_term')  String? contractTerm, @JsonKey(name: 'monthly_debt')  String? monthlyDebt, @JsonKey(name: 'contract_amount')  String? contractAmount, @JsonKey(name: 'pre_pay')  String? prePay, @JsonKey(name: 'total_paid_amount')  String? totalPaidAmount, @JsonKey(name: 'payment_date')  int? paymentDate, @JsonKey(name: 'balance_amount')  String? balanceAmount, @JsonKey(name: 'current_balance_amount')  String? currentBalanceAmount, @JsonKey(name: 'overdue_amount')  String? overdueAmount, @JsonKey(name: 'partner')  String? partner, @JsonKey(name: 'partner_branch_id')  int? partnerBranchId, @JsonKey(name: 'partner_branch')  String? partnerBranch, @JsonKey(name: 'underwriter')  String? underwriter, @JsonKey(name: 'overdue_stage')  String? overdueStage, @JsonKey(name: 'overdue_time')  int? overdueTime, @JsonKey(name: 'last_payment_time')  String? lastPaymentTime, @JsonKey(name: 'is_debtor')  int? isDebtor, @JsonKey(name: 'is_ended')  int? isEnded, @JsonKey(name: 'contract_status')  String? contractStatus, @JsonKey(name: 'pinfl')  String? pinfl, @JsonKey(name: 'passport_seria')  String? passportSeria, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'middle_name')  String? middleName,  int? sex, @JsonKey(name: 'birth_date')  String? birthDate, @JsonKey(name: 'work_place')  String? workPlace, @JsonKey(name: 'city_code')  int? cityCode, @JsonKey(name: 'address')  String? address)  $default,) {final _that = this;
switch (_that) {
case _DataModel():
return $default(_that.id,_that.clientId,_that.agentId,_that.contractId,_that.isAccepted,_that.isPhoto,_that.isComment,_that.isDate,_that.isLocation,_that.regionId,_that.districtId,_that.createdAt,_that.updatedAt,_that.companyId,_that.contractNumber,_that.startDate,_that.endDate,_that.contractTerm,_that.monthlyDebt,_that.contractAmount,_that.prePay,_that.totalPaidAmount,_that.paymentDate,_that.balanceAmount,_that.currentBalanceAmount,_that.overdueAmount,_that.partner,_that.partnerBranchId,_that.partnerBranch,_that.underwriter,_that.overdueStage,_that.overdueTime,_that.lastPaymentTime,_that.isDebtor,_that.isEnded,_that.contractStatus,_that.pinfl,_that.passportSeria,_that.fullName,_that.firstName,_that.lastName,_that.middleName,_that.sex,_that.birthDate,_that.workPlace,_that.cityCode,_that.address);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'client_id')  int? clientId, @JsonKey(name: 'agent_id')  int? agentId, @JsonKey(name: 'contract_id')  int? contractId, @JsonKey(name: 'is_accepted')  int? isAccepted, @JsonKey(name: 'is_photo')  int? isPhoto, @JsonKey(name: 'is_comment')  int? isComment, @JsonKey(name: 'is_date')  int? isDate, @JsonKey(name: 'is_location')  int? isLocation, @JsonKey(name: 'region_id')  String? regionId, @JsonKey(name: 'district_id')  String? districtId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'company_id')  int? companyId, @JsonKey(name: 'contract_number')  String? contractNumber, @JsonKey(name: 'start_date')  String? startDate, @JsonKey(name: 'end_date')  String? endDate, @JsonKey(name: 'contract_term')  String? contractTerm, @JsonKey(name: 'monthly_debt')  String? monthlyDebt, @JsonKey(name: 'contract_amount')  String? contractAmount, @JsonKey(name: 'pre_pay')  String? prePay, @JsonKey(name: 'total_paid_amount')  String? totalPaidAmount, @JsonKey(name: 'payment_date')  int? paymentDate, @JsonKey(name: 'balance_amount')  String? balanceAmount, @JsonKey(name: 'current_balance_amount')  String? currentBalanceAmount, @JsonKey(name: 'overdue_amount')  String? overdueAmount, @JsonKey(name: 'partner')  String? partner, @JsonKey(name: 'partner_branch_id')  int? partnerBranchId, @JsonKey(name: 'partner_branch')  String? partnerBranch, @JsonKey(name: 'underwriter')  String? underwriter, @JsonKey(name: 'overdue_stage')  String? overdueStage, @JsonKey(name: 'overdue_time')  int? overdueTime, @JsonKey(name: 'last_payment_time')  String? lastPaymentTime, @JsonKey(name: 'is_debtor')  int? isDebtor, @JsonKey(name: 'is_ended')  int? isEnded, @JsonKey(name: 'contract_status')  String? contractStatus, @JsonKey(name: 'pinfl')  String? pinfl, @JsonKey(name: 'passport_seria')  String? passportSeria, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'first_name')  String? firstName, @JsonKey(name: 'last_name')  String? lastName, @JsonKey(name: 'middle_name')  String? middleName,  int? sex, @JsonKey(name: 'birth_date')  String? birthDate, @JsonKey(name: 'work_place')  String? workPlace, @JsonKey(name: 'city_code')  int? cityCode, @JsonKey(name: 'address')  String? address)?  $default,) {final _that = this;
switch (_that) {
case _DataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.agentId,_that.contractId,_that.isAccepted,_that.isPhoto,_that.isComment,_that.isDate,_that.isLocation,_that.regionId,_that.districtId,_that.createdAt,_that.updatedAt,_that.companyId,_that.contractNumber,_that.startDate,_that.endDate,_that.contractTerm,_that.monthlyDebt,_that.contractAmount,_that.prePay,_that.totalPaidAmount,_that.paymentDate,_that.balanceAmount,_that.currentBalanceAmount,_that.overdueAmount,_that.partner,_that.partnerBranchId,_that.partnerBranch,_that.underwriter,_that.overdueStage,_that.overdueTime,_that.lastPaymentTime,_that.isDebtor,_that.isEnded,_that.contractStatus,_that.pinfl,_that.passportSeria,_that.fullName,_that.firstName,_that.lastName,_that.middleName,_that.sex,_that.birthDate,_that.workPlace,_that.cityCode,_that.address);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DataModel implements DataModel {
  const _DataModel({this.id, @JsonKey(name: 'client_id') this.clientId, @JsonKey(name: 'agent_id') this.agentId, @JsonKey(name: 'contract_id') this.contractId, @JsonKey(name: 'is_accepted') this.isAccepted, @JsonKey(name: 'is_photo') this.isPhoto, @JsonKey(name: 'is_comment') this.isComment, @JsonKey(name: 'is_date') this.isDate, @JsonKey(name: 'is_location') this.isLocation, @JsonKey(name: 'region_id') this.regionId, @JsonKey(name: 'district_id') this.districtId, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'company_id') this.companyId, @JsonKey(name: 'contract_number') this.contractNumber, @JsonKey(name: 'start_date') this.startDate, @JsonKey(name: 'end_date') this.endDate, @JsonKey(name: 'contract_term') this.contractTerm, @JsonKey(name: 'monthly_debt') this.monthlyDebt, @JsonKey(name: 'contract_amount') this.contractAmount, @JsonKey(name: 'pre_pay') this.prePay, @JsonKey(name: 'total_paid_amount') this.totalPaidAmount, @JsonKey(name: 'payment_date') this.paymentDate, @JsonKey(name: 'balance_amount') this.balanceAmount, @JsonKey(name: 'current_balance_amount') this.currentBalanceAmount, @JsonKey(name: 'overdue_amount') this.overdueAmount, @JsonKey(name: 'partner') this.partner, @JsonKey(name: 'partner_branch_id') this.partnerBranchId, @JsonKey(name: 'partner_branch') this.partnerBranch, @JsonKey(name: 'underwriter') this.underwriter, @JsonKey(name: 'overdue_stage') this.overdueStage, @JsonKey(name: 'overdue_time') this.overdueTime, @JsonKey(name: 'last_payment_time') this.lastPaymentTime, @JsonKey(name: 'is_debtor') this.isDebtor, @JsonKey(name: 'is_ended') this.isEnded, @JsonKey(name: 'contract_status') this.contractStatus, @JsonKey(name: 'pinfl') this.pinfl, @JsonKey(name: 'passport_seria') this.passportSeria, @JsonKey(name: 'full_name') this.fullName, @JsonKey(name: 'first_name') this.firstName, @JsonKey(name: 'last_name') this.lastName, @JsonKey(name: 'middle_name') this.middleName, this.sex, @JsonKey(name: 'birth_date') this.birthDate, @JsonKey(name: 'work_place') this.workPlace, @JsonKey(name: 'city_code') this.cityCode, @JsonKey(name: 'address') this.address});
  factory _DataModel.fromJson(Map<String, dynamic> json) => _$DataModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'client_id') final  int? clientId;
@override@JsonKey(name: 'agent_id') final  int? agentId;
@override@JsonKey(name: 'contract_id') final  int? contractId;
@override@JsonKey(name: 'is_accepted') final  int? isAccepted;
@override@JsonKey(name: 'is_photo') final  int? isPhoto;
@override@JsonKey(name: 'is_comment') final  int? isComment;
@override@JsonKey(name: 'is_date') final  int? isDate;
@override@JsonKey(name: 'is_location') final  int? isLocation;
@override@JsonKey(name: 'region_id') final  String? regionId;
@override@JsonKey(name: 'district_id') final  String? districtId;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'company_id') final  int? companyId;
@override@JsonKey(name: 'contract_number') final  String? contractNumber;
@override@JsonKey(name: 'start_date') final  String? startDate;
@override@JsonKey(name: 'end_date') final  String? endDate;
@override@JsonKey(name: 'contract_term') final  String? contractTerm;
@override@JsonKey(name: 'monthly_debt') final  String? monthlyDebt;
@override@JsonKey(name: 'contract_amount') final  String? contractAmount;
@override@JsonKey(name: 'pre_pay') final  String? prePay;
@override@JsonKey(name: 'total_paid_amount') final  String? totalPaidAmount;
@override@JsonKey(name: 'payment_date') final  int? paymentDate;
@override@JsonKey(name: 'balance_amount') final  String? balanceAmount;
@override@JsonKey(name: 'current_balance_amount') final  String? currentBalanceAmount;
@override@JsonKey(name: 'overdue_amount') final  String? overdueAmount;
@override@JsonKey(name: 'partner') final  String? partner;
@override@JsonKey(name: 'partner_branch_id') final  int? partnerBranchId;
@override@JsonKey(name: 'partner_branch') final  String? partnerBranch;
@override@JsonKey(name: 'underwriter') final  String? underwriter;
@override@JsonKey(name: 'overdue_stage') final  String? overdueStage;
@override@JsonKey(name: 'overdue_time') final  int? overdueTime;
@override@JsonKey(name: 'last_payment_time') final  String? lastPaymentTime;
@override@JsonKey(name: 'is_debtor') final  int? isDebtor;
@override@JsonKey(name: 'is_ended') final  int? isEnded;
@override@JsonKey(name: 'contract_status') final  String? contractStatus;
@override@JsonKey(name: 'pinfl') final  String? pinfl;
@override@JsonKey(name: 'passport_seria') final  String? passportSeria;
@override@JsonKey(name: 'full_name') final  String? fullName;
@override@JsonKey(name: 'first_name') final  String? firstName;
@override@JsonKey(name: 'last_name') final  String? lastName;
@override@JsonKey(name: 'middle_name') final  String? middleName;
@override final  int? sex;
@override@JsonKey(name: 'birth_date') final  String? birthDate;
@override@JsonKey(name: 'work_place') final  String? workPlace;
@override@JsonKey(name: 'city_code') final  int? cityCode;
@override@JsonKey(name: 'address') final  String? address;

/// Create a copy of DataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataModelCopyWith<_DataModel> get copyWith => __$DataModelCopyWithImpl<_DataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DataModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.isAccepted, isAccepted) || other.isAccepted == isAccepted)&&(identical(other.isPhoto, isPhoto) || other.isPhoto == isPhoto)&&(identical(other.isComment, isComment) || other.isComment == isComment)&&(identical(other.isDate, isDate) || other.isDate == isDate)&&(identical(other.isLocation, isLocation) || other.isLocation == isLocation)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.contractNumber, contractNumber) || other.contractNumber == contractNumber)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.contractTerm, contractTerm) || other.contractTerm == contractTerm)&&(identical(other.monthlyDebt, monthlyDebt) || other.monthlyDebt == monthlyDebt)&&(identical(other.contractAmount, contractAmount) || other.contractAmount == contractAmount)&&(identical(other.prePay, prePay) || other.prePay == prePay)&&(identical(other.totalPaidAmount, totalPaidAmount) || other.totalPaidAmount == totalPaidAmount)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.balanceAmount, balanceAmount) || other.balanceAmount == balanceAmount)&&(identical(other.currentBalanceAmount, currentBalanceAmount) || other.currentBalanceAmount == currentBalanceAmount)&&(identical(other.overdueAmount, overdueAmount) || other.overdueAmount == overdueAmount)&&(identical(other.partner, partner) || other.partner == partner)&&(identical(other.partnerBranchId, partnerBranchId) || other.partnerBranchId == partnerBranchId)&&(identical(other.partnerBranch, partnerBranch) || other.partnerBranch == partnerBranch)&&(identical(other.underwriter, underwriter) || other.underwriter == underwriter)&&(identical(other.overdueStage, overdueStage) || other.overdueStage == overdueStage)&&(identical(other.overdueTime, overdueTime) || other.overdueTime == overdueTime)&&(identical(other.lastPaymentTime, lastPaymentTime) || other.lastPaymentTime == lastPaymentTime)&&(identical(other.isDebtor, isDebtor) || other.isDebtor == isDebtor)&&(identical(other.isEnded, isEnded) || other.isEnded == isEnded)&&(identical(other.contractStatus, contractStatus) || other.contractStatus == contractStatus)&&(identical(other.pinfl, pinfl) || other.pinfl == pinfl)&&(identical(other.passportSeria, passportSeria) || other.passportSeria == passportSeria)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.middleName, middleName) || other.middleName == middleName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.workPlace, workPlace) || other.workPlace == workPlace)&&(identical(other.cityCode, cityCode) || other.cityCode == cityCode)&&(identical(other.address, address) || other.address == address));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,agentId,contractId,isAccepted,isPhoto,isComment,isDate,isLocation,regionId,districtId,createdAt,updatedAt,companyId,contractNumber,startDate,endDate,contractTerm,monthlyDebt,contractAmount,prePay,totalPaidAmount,paymentDate,balanceAmount,currentBalanceAmount,overdueAmount,partner,partnerBranchId,partnerBranch,underwriter,overdueStage,overdueTime,lastPaymentTime,isDebtor,isEnded,contractStatus,pinfl,passportSeria,fullName,firstName,lastName,middleName,sex,birthDate,workPlace,cityCode,address]);

@override
String toString() {
  return 'DataModel(id: $id, clientId: $clientId, agentId: $agentId, contractId: $contractId, isAccepted: $isAccepted, isPhoto: $isPhoto, isComment: $isComment, isDate: $isDate, isLocation: $isLocation, regionId: $regionId, districtId: $districtId, createdAt: $createdAt, updatedAt: $updatedAt, companyId: $companyId, contractNumber: $contractNumber, startDate: $startDate, endDate: $endDate, contractTerm: $contractTerm, monthlyDebt: $monthlyDebt, contractAmount: $contractAmount, prePay: $prePay, totalPaidAmount: $totalPaidAmount, paymentDate: $paymentDate, balanceAmount: $balanceAmount, currentBalanceAmount: $currentBalanceAmount, overdueAmount: $overdueAmount, partner: $partner, partnerBranchId: $partnerBranchId, partnerBranch: $partnerBranch, underwriter: $underwriter, overdueStage: $overdueStage, overdueTime: $overdueTime, lastPaymentTime: $lastPaymentTime, isDebtor: $isDebtor, isEnded: $isEnded, contractStatus: $contractStatus, pinfl: $pinfl, passportSeria: $passportSeria, fullName: $fullName, firstName: $firstName, lastName: $lastName, middleName: $middleName, sex: $sex, birthDate: $birthDate, workPlace: $workPlace, cityCode: $cityCode, address: $address)';
}


}

/// @nodoc
abstract mixin class _$DataModelCopyWith<$Res> implements $DataModelCopyWith<$Res> {
  factory _$DataModelCopyWith(_DataModel value, $Res Function(_DataModel) _then) = __$DataModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'client_id') int? clientId,@JsonKey(name: 'agent_id') int? agentId,@JsonKey(name: 'contract_id') int? contractId,@JsonKey(name: 'is_accepted') int? isAccepted,@JsonKey(name: 'is_photo') int? isPhoto,@JsonKey(name: 'is_comment') int? isComment,@JsonKey(name: 'is_date') int? isDate,@JsonKey(name: 'is_location') int? isLocation,@JsonKey(name: 'region_id') String? regionId,@JsonKey(name: 'district_id') String? districtId,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'company_id') int? companyId,@JsonKey(name: 'contract_number') String? contractNumber,@JsonKey(name: 'start_date') String? startDate,@JsonKey(name: 'end_date') String? endDate,@JsonKey(name: 'contract_term') String? contractTerm,@JsonKey(name: 'monthly_debt') String? monthlyDebt,@JsonKey(name: 'contract_amount') String? contractAmount,@JsonKey(name: 'pre_pay') String? prePay,@JsonKey(name: 'total_paid_amount') String? totalPaidAmount,@JsonKey(name: 'payment_date') int? paymentDate,@JsonKey(name: 'balance_amount') String? balanceAmount,@JsonKey(name: 'current_balance_amount') String? currentBalanceAmount,@JsonKey(name: 'overdue_amount') String? overdueAmount,@JsonKey(name: 'partner') String? partner,@JsonKey(name: 'partner_branch_id') int? partnerBranchId,@JsonKey(name: 'partner_branch') String? partnerBranch,@JsonKey(name: 'underwriter') String? underwriter,@JsonKey(name: 'overdue_stage') String? overdueStage,@JsonKey(name: 'overdue_time') int? overdueTime,@JsonKey(name: 'last_payment_time') String? lastPaymentTime,@JsonKey(name: 'is_debtor') int? isDebtor,@JsonKey(name: 'is_ended') int? isEnded,@JsonKey(name: 'contract_status') String? contractStatus,@JsonKey(name: 'pinfl') String? pinfl,@JsonKey(name: 'passport_seria') String? passportSeria,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'first_name') String? firstName,@JsonKey(name: 'last_name') String? lastName,@JsonKey(name: 'middle_name') String? middleName, int? sex,@JsonKey(name: 'birth_date') String? birthDate,@JsonKey(name: 'work_place') String? workPlace,@JsonKey(name: 'city_code') int? cityCode,@JsonKey(name: 'address') String? address
});




}
/// @nodoc
class __$DataModelCopyWithImpl<$Res>
    implements _$DataModelCopyWith<$Res> {
  __$DataModelCopyWithImpl(this._self, this._then);

  final _DataModel _self;
  final $Res Function(_DataModel) _then;

/// Create a copy of DataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? clientId = freezed,Object? agentId = freezed,Object? contractId = freezed,Object? isAccepted = freezed,Object? isPhoto = freezed,Object? isComment = freezed,Object? isDate = freezed,Object? isLocation = freezed,Object? regionId = freezed,Object? districtId = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? companyId = freezed,Object? contractNumber = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? contractTerm = freezed,Object? monthlyDebt = freezed,Object? contractAmount = freezed,Object? prePay = freezed,Object? totalPaidAmount = freezed,Object? paymentDate = freezed,Object? balanceAmount = freezed,Object? currentBalanceAmount = freezed,Object? overdueAmount = freezed,Object? partner = freezed,Object? partnerBranchId = freezed,Object? partnerBranch = freezed,Object? underwriter = freezed,Object? overdueStage = freezed,Object? overdueTime = freezed,Object? lastPaymentTime = freezed,Object? isDebtor = freezed,Object? isEnded = freezed,Object? contractStatus = freezed,Object? pinfl = freezed,Object? passportSeria = freezed,Object? fullName = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? middleName = freezed,Object? sex = freezed,Object? birthDate = freezed,Object? workPlace = freezed,Object? cityCode = freezed,Object? address = freezed,}) {
  return _then(_DataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int?,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as int?,contractId: freezed == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as int?,isAccepted: freezed == isAccepted ? _self.isAccepted : isAccepted // ignore: cast_nullable_to_non_nullable
as int?,isPhoto: freezed == isPhoto ? _self.isPhoto : isPhoto // ignore: cast_nullable_to_non_nullable
as int?,isComment: freezed == isComment ? _self.isComment : isComment // ignore: cast_nullable_to_non_nullable
as int?,isDate: freezed == isDate ? _self.isDate : isDate // ignore: cast_nullable_to_non_nullable
as int?,isLocation: freezed == isLocation ? _self.isLocation : isLocation // ignore: cast_nullable_to_non_nullable
as int?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as String?,districtId: freezed == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,companyId: freezed == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as int?,contractNumber: freezed == contractNumber ? _self.contractNumber : contractNumber // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,contractTerm: freezed == contractTerm ? _self.contractTerm : contractTerm // ignore: cast_nullable_to_non_nullable
as String?,monthlyDebt: freezed == monthlyDebt ? _self.monthlyDebt : monthlyDebt // ignore: cast_nullable_to_non_nullable
as String?,contractAmount: freezed == contractAmount ? _self.contractAmount : contractAmount // ignore: cast_nullable_to_non_nullable
as String?,prePay: freezed == prePay ? _self.prePay : prePay // ignore: cast_nullable_to_non_nullable
as String?,totalPaidAmount: freezed == totalPaidAmount ? _self.totalPaidAmount : totalPaidAmount // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as int?,balanceAmount: freezed == balanceAmount ? _self.balanceAmount : balanceAmount // ignore: cast_nullable_to_non_nullable
as String?,currentBalanceAmount: freezed == currentBalanceAmount ? _self.currentBalanceAmount : currentBalanceAmount // ignore: cast_nullable_to_non_nullable
as String?,overdueAmount: freezed == overdueAmount ? _self.overdueAmount : overdueAmount // ignore: cast_nullable_to_non_nullable
as String?,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as String?,partnerBranchId: freezed == partnerBranchId ? _self.partnerBranchId : partnerBranchId // ignore: cast_nullable_to_non_nullable
as int?,partnerBranch: freezed == partnerBranch ? _self.partnerBranch : partnerBranch // ignore: cast_nullable_to_non_nullable
as String?,underwriter: freezed == underwriter ? _self.underwriter : underwriter // ignore: cast_nullable_to_non_nullable
as String?,overdueStage: freezed == overdueStage ? _self.overdueStage : overdueStage // ignore: cast_nullable_to_non_nullable
as String?,overdueTime: freezed == overdueTime ? _self.overdueTime : overdueTime // ignore: cast_nullable_to_non_nullable
as int?,lastPaymentTime: freezed == lastPaymentTime ? _self.lastPaymentTime : lastPaymentTime // ignore: cast_nullable_to_non_nullable
as String?,isDebtor: freezed == isDebtor ? _self.isDebtor : isDebtor // ignore: cast_nullable_to_non_nullable
as int?,isEnded: freezed == isEnded ? _self.isEnded : isEnded // ignore: cast_nullable_to_non_nullable
as int?,contractStatus: freezed == contractStatus ? _self.contractStatus : contractStatus // ignore: cast_nullable_to_non_nullable
as String?,pinfl: freezed == pinfl ? _self.pinfl : pinfl // ignore: cast_nullable_to_non_nullable
as String?,passportSeria: freezed == passportSeria ? _self.passportSeria : passportSeria // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,middleName: freezed == middleName ? _self.middleName : middleName // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as int?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,workPlace: freezed == workPlace ? _self.workPlace : workPlace // ignore: cast_nullable_to_non_nullable
as String?,cityCode: freezed == cityCode ? _self.cityCode : cityCode // ignore: cast_nullable_to_non_nullable
as int?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
