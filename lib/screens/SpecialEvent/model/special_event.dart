import 'package:freezed_annotation/freezed_annotation.dart';

part 'special_event.freezed.dart';
part 'special_event.g.dart';

@freezed
class SpecialEventModel with _$SpecialEventModel {
  const factory SpecialEventModel({
    @JsonKey(name: 'accepted_count') int? acceptedCount,
    @JsonKey(name: 'rejected_count') int? rejectedCount,
    @JsonKey(name: 'all') int? allCount,
    @JsonKey(name: 'result') List<DataModel>? items,
  }) = _SpecialEventModel;

  factory SpecialEventModel.fromJson(Map<String, dynamic> json) =>
      _$SpecialEventModelFromJson(json);

  @override
  // TODO: implement acceptedCount
  int? get acceptedCount => throw UnimplementedError();

  @override
  // TODO: implement allCount
  int? get allCount => throw UnimplementedError();

  @override
  // TODO: implement items
  List<DataModel>? get items => throw UnimplementedError();

  @override
  // TODO: implement rejectedCount
  int? get rejectedCount => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }
}

@freezed
class DataModel with _$DataModel {
  const factory DataModel({
    int? id,
    @JsonKey(name: 'client_id') int? clientId,
    @JsonKey(name: 'agent_id') int? agentId,
    @JsonKey(name: 'contract_id') int? contractId,
    @JsonKey(name: 'is_accepted') int? isAccepted,
    @JsonKey(name: 'is_photo') int? isPhoto,
    @JsonKey(name: 'is_comment') int? isComment,
    @JsonKey(name: 'is_date') int? isDate,
    @JsonKey(name: 'is_location') int? isLocation,
    @JsonKey(name: 'region_id') String? regionId,
    @JsonKey(name: 'district_id') String? districtId,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'company_id') int? companyId,
    @JsonKey(name: 'contract_number') String? contractNumber,
    @JsonKey(name: 'start_date') String? startDate,
    @JsonKey(name: 'end_date') String? endDate,
    @JsonKey(name: 'contract_term') String? contractTerm,
    @JsonKey(name: 'monthly_debt') String? monthlyDebt,
    @JsonKey(name: 'contract_amount') String? contractAmount,
    @JsonKey(name: 'pre_pay') String? prePay,
    @JsonKey(name: 'total_paid_amount') String? totalPaidAmount,
    @JsonKey(name: 'payment_date') int? paymentDate,
    @JsonKey(name: 'balance_amount') String? balanceAmount,
    @JsonKey(name: 'current_balance_amount') String? currentBalanceAmount,
    @JsonKey(name: 'overdue_amount') String? overdueAmount,
    @JsonKey(name: 'partner') String? partner,
    @JsonKey(name: 'partner_branch_id') int? partnerBranchId,
    @JsonKey(name: 'partner_branch') String? partnerBranch,
    @JsonKey(name: 'underwriter') String? underwriter,
    @JsonKey(name: 'overdue_stage') String? overdueStage,
    @JsonKey(name: 'overdue_time') int? overdueTime,
    @JsonKey(name: 'last_payment_time') String? lastPaymentTime,
    @JsonKey(name: 'is_debtor') int? isDebtor,
    @JsonKey(name: 'is_ended') int? isEnded,
    @JsonKey(name: 'contract_status') String? contractStatus,
    @JsonKey(name: 'pinfl') String? pinfl,
    @JsonKey(name: 'passport_seria') String? passportSeria,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'first_name') String? firstName,
    @JsonKey(name: 'last_name') String? lastName,
    @JsonKey(name: 'middle_name') String? middleName,
    int? sex,
    @JsonKey(name: 'birth_date') String? birthDate,
    @JsonKey(name: 'work_place') String? workPlace,
    @JsonKey(name: 'city_code') int? cityCode,
    @JsonKey(name: 'address') String? address,
  }) = _DataModel;

  factory DataModel.fromJson(Map<String, dynamic> json) =>
      _$DataModelFromJson(json);

  @override
  // TODO: implement address
  String? get address => throw UnimplementedError();

  @override
  // TODO: implement agentId
  int? get agentId => throw UnimplementedError();

  @override
  // TODO: implement balanceAmount
  String? get balanceAmount => throw UnimplementedError();

  @override
  // TODO: implement birthDate
  String? get birthDate => throw UnimplementedError();

  @override
  // TODO: implement cityCode
  int? get cityCode => throw UnimplementedError();

  @override
  // TODO: implement clientId
  int? get clientId => throw UnimplementedError();

  @override
  // TODO: implement companyId
  int? get companyId => throw UnimplementedError();

  @override
  // TODO: implement contractAmount
  String? get contractAmount => throw UnimplementedError();

  @override
  // TODO: implement contractId
  int? get contractId => throw UnimplementedError();

  @override
  // TODO: implement contractNumber
  String? get contractNumber => throw UnimplementedError();

  @override
  // TODO: implement contractStatus
  String? get contractStatus => throw UnimplementedError();

  @override
  // TODO: implement contractTerm
  String? get contractTerm => throw UnimplementedError();

  @override
  // TODO: implement createdAt
  String? get createdAt => throw UnimplementedError();

  @override
  // TODO: implement currentBalanceAmount
  String? get currentBalanceAmount => throw UnimplementedError();

  @override
  // TODO: implement districtId
  String? get districtId => throw UnimplementedError();

  @override
  // TODO: implement endDate
  String? get endDate => throw UnimplementedError();

  @override
  // TODO: implement firstName
  String? get firstName => throw UnimplementedError();

  @override
  // TODO: implement fullName
  String? get fullName => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement isAccepted
  int? get isAccepted => throw UnimplementedError();

  @override
  // TODO: implement isComment
  int? get isComment => throw UnimplementedError();

  @override
  // TODO: implement isDate
  int? get isDate => throw UnimplementedError();

  @override
  // TODO: implement isDebtor
  int? get isDebtor => throw UnimplementedError();

  @override
  // TODO: implement isEnded
  int? get isEnded => throw UnimplementedError();

  @override
  // TODO: implement isLocation
  int? get isLocation => throw UnimplementedError();

  @override
  // TODO: implement isPhoto
  int? get isPhoto => throw UnimplementedError();

  @override
  // TODO: implement lastName
  String? get lastName => throw UnimplementedError();

  @override
  // TODO: implement lastPaymentTime
  String? get lastPaymentTime => throw UnimplementedError();

  @override
  // TODO: implement middleName
  String? get middleName => throw UnimplementedError();

  @override
  // TODO: implement monthlyDebt
  String? get monthlyDebt => throw UnimplementedError();

  @override
  // TODO: implement overdueAmount
  String? get overdueAmount => throw UnimplementedError();

  @override
  // TODO: implement overdueStage
  String? get overdueStage => throw UnimplementedError();

  @override
  // TODO: implement overdueTime
  int? get overdueTime => throw UnimplementedError();

  @override
  // TODO: implement partner
  String? get partner => throw UnimplementedError();

  @override
  // TODO: implement partnerBranch
  String? get partnerBranch => throw UnimplementedError();

  @override
  // TODO: implement partnerBranchId
  int? get partnerBranchId => throw UnimplementedError();

  @override
  // TODO: implement passportSeria
  String? get passportSeria => throw UnimplementedError();

  @override
  // TODO: implement paymentDate
  int? get paymentDate => throw UnimplementedError();

  @override
  // TODO: implement pinfl
  String? get pinfl => throw UnimplementedError();

  @override
  // TODO: implement prePay
  String? get prePay => throw UnimplementedError();

  @override
  // TODO: implement regionId
  String? get regionId => throw UnimplementedError();

  @override
  // TODO: implement sex
  int? get sex => throw UnimplementedError();

  @override
  // TODO: implement startDate
  String? get startDate => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement totalPaidAmount
  String? get totalPaidAmount => throw UnimplementedError();

  @override
  // TODO: implement underwriter
  String? get underwriter => throw UnimplementedError();

  @override
  // TODO: implement updatedAt
  String? get updatedAt => throw UnimplementedError();

  @override
  // TODO: implement workPlace
  String? get workPlace => throw UnimplementedError();
}
