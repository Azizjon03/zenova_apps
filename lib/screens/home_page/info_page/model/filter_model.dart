import 'package:freezed_annotation/freezed_annotation.dart';

part 'filter_model.freezed.dart';
part 'filter_model.g.dart';

@freezed
class FilterModel with _$FilterModel {
  const factory FilterModel({@JsonKey(name: 'data') List<Data>? data}) =
      _FilterModel;

  factory FilterModel.fromJson(Map<String, dynamic> json) =>
      _$FilterModelFromJson(json);

  @override
  // TODO: implement data
  List<Data>? get data => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }
}

@freezed
class Data with _$Data {
  const factory Data({
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'contract_id') int? contract_id,
    @JsonKey(name: 'agent_id') int? agent_id,
    @JsonKey(name: 'region_id') String? region_id,
    @JsonKey(name: 'district_id') String? district_id,
    @JsonKey(name: 'approved_by') int? approved_by,
    @JsonKey(name: 'reason_by_agent') String? reason_by_agent,
    @JsonKey(name: 'comment_by_agent') dynamic comment_by_agent,
    @JsonKey(name: 'comment_by_approver') String? comment_by_approver,
    @JsonKey(name: 'status') String? status,
    @JsonKey(name: 'created_at') String? created_at,
    @JsonKey(name: 'updated_at') String? updated_at,
    @JsonKey(name: 'contract') Contract? contract,
    @JsonKey(name: 'region') Region? region,
    @JsonKey(name: 'district') District? district,
  }) = _Data;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  @override
  // TODO: implement agent_id
  int? get agent_id => throw UnimplementedError();

  @override
  // TODO: implement approved_by
  int? get approved_by => throw UnimplementedError();

  @override
  // TODO: implement comment_by_agent
  get comment_by_agent => throw UnimplementedError();

  @override
  // TODO: implement comment_by_approver
  String? get comment_by_approver => throw UnimplementedError();

  @override
  // TODO: implement contract
  Contract? get contract => throw UnimplementedError();

  @override
  // TODO: implement contract_id
  int? get contract_id => throw UnimplementedError();

  @override
  // TODO: implement created_at
  String? get created_at => throw UnimplementedError();

  @override
  // TODO: implement district
  District? get district => throw UnimplementedError();

  @override
  // TODO: implement district_id
  String? get district_id => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement reason_by_agent
  String? get reason_by_agent => throw UnimplementedError();

  @override
  // TODO: implement region
  Region? get region => throw UnimplementedError();

  @override
  // TODO: implement region_id
  String? get region_id => throw UnimplementedError();

  @override
  // TODO: implement status
  String? get status => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement updated_at
  String? get updated_at => throw UnimplementedError();
}

@freezed
class Contract with _$Contract {
  const factory Contract({
    int? id,
    int? client_id,
    int? company_id,
    String? contract_number,
    String? start_date,
    String? end_date,
    String? contract_term,
    String? monthly_debt,
    String? contract_amount,
    String? pre_pay,
    String? total_paid_amount,
    int? payment_date,
    String? balance_amount,
    String? current_balance_bmount,
    String? overdue_amount,
    String? partner,
    int? partner_branch_id,
    String? partner_branch,
    String? underwriter,
    String? overdue_stage,
    int? overdue_time,
    String? last_payment_time,
    dynamic created_at,
    String? updated_at,
    int? is_debtor,
    int? is_ended,
    String? contract_status,
    int? is_sud,
    String? costs,
    States? states,
    List<ContractCost>? contractCosts,
  }) = _Contract;

  factory Contract.fromJson(Map<String, dynamic> json) =>
      _$ContractFromJson(json);

  @override
  // TODO: implement balance_amount
  String? get balance_amount => throw UnimplementedError();

  @override
  // TODO: implement client_id
  int? get client_id => throw UnimplementedError();

  @override
  // TODO: implement company_id
  int? get company_id => throw UnimplementedError();

  @override
  // TODO: implement contractCosts
  List<ContractCost>? get contractCosts => throw UnimplementedError();

  @override
  // TODO: implement contract_amount
  String? get contract_amount => throw UnimplementedError();

  @override
  // TODO: implement contract_number
  String? get contract_number => throw UnimplementedError();

  @override
  // TODO: implement contract_status
  String? get contract_status => throw UnimplementedError();

  @override
  // TODO: implement contract_term
  String? get contract_term => throw UnimplementedError();

  @override
  // TODO: implement costs
  String? get costs => throw UnimplementedError();

  @override
  // TODO: implement created_at
  get created_at => throw UnimplementedError();

  @override
  // TODO: implement current_balance_bmount
  String? get current_balance_bmount => throw UnimplementedError();

  @override
  // TODO: implement end_date
  String? get end_date => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement is_debtor
  int? get is_debtor => throw UnimplementedError();

  @override
  // TODO: implement is_ended
  int? get is_ended => throw UnimplementedError();

  @override
  // TODO: implement is_sud
  int? get is_sud => throw UnimplementedError();

  @override
  // TODO: implement last_payment_time
  String? get last_payment_time => throw UnimplementedError();

  @override
  // TODO: implement monthly_debt
  String? get monthly_debt => throw UnimplementedError();

  @override
  // TODO: implement overdue_amount
  String? get overdue_amount => throw UnimplementedError();

  @override
  // TODO: implement overdue_stage
  String? get overdue_stage => throw UnimplementedError();

  @override
  // TODO: implement overdue_time
  int? get overdue_time => throw UnimplementedError();

  @override
  // TODO: implement partner
  String? get partner => throw UnimplementedError();

  @override
  // TODO: implement partner_branch
  String? get partner_branch => throw UnimplementedError();

  @override
  // TODO: implement partner_branch_id
  int? get partner_branch_id => throw UnimplementedError();

  @override
  // TODO: implement payment_date
  int? get payment_date => throw UnimplementedError();

  @override
  // TODO: implement pre_pay
  String? get pre_pay => throw UnimplementedError();

  @override
  // TODO: implement start_date
  String? get start_date => throw UnimplementedError();

  @override
  // TODO: implement states
  States? get states => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement total_paid_amount
  String? get total_paid_amount => throw UnimplementedError();

  @override
  // TODO: implement underwriter
  String? get underwriter => throw UnimplementedError();

  @override
  // TODO: implement updated_at
  String? get updated_at => throw UnimplementedError();
}

@freezed
class ContractCost with _$ContractCost {
  const factory ContractCost({
    int? id,
    int? contract_id,
    String? name,
    String? amount,
    String? paid_amount,
    String? status,
    dynamic description,
    String? created_at,
    String? updated_at,
    String? originator_type,
    String? originator_id,
  }) = _ContractCost;

  factory ContractCost.fromJson(Map<String, dynamic> json) =>
      _$ContractCostFromJson(json);

  @override
  // TODO: implement amount
  String? get amount => throw UnimplementedError();

  @override
  // TODO: implement contract_id
  int? get contract_id => throw UnimplementedError();

  @override
  // TODO: implement created_at
  String? get created_at => throw UnimplementedError();

  @override
  // TODO: implement description
  get description => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement name
  String? get name => throw UnimplementedError();

  @override
  // TODO: implement originator_id
  String? get originator_id => throw UnimplementedError();

  @override
  // TODO: implement originator_type
  String? get originator_type => throw UnimplementedError();

  @override
  // TODO: implement paid_amount
  String? get paid_amount => throw UnimplementedError();

  @override
  // TODO: implement status
  String? get status => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement updated_at
  String? get updated_at => throw UnimplementedError();
}

@freezed
class States with _$States {
  const factory States({
    dynamic today,
    dynamic pre,
    dynamic delay_30,
    dynamic calls_delay_30_one,
    dynamic calls_delay_30_two,
    dynamic calls_delay_30_three,
    dynamic delay_60,
    dynamic delay_90,
    dynamic call_payment,
  }) = _States;

  factory States.fromJson(Map<String, dynamic> json) => _$StatesFromJson(json);

  @override
  // TODO: implement call_payment
  get call_payment => throw UnimplementedError();

  @override
  // TODO: implement calls_delay_30_one
  get calls_delay_30_one => throw UnimplementedError();

  @override
  // TODO: implement calls_delay_30_three
  get calls_delay_30_three => throw UnimplementedError();

  @override
  // TODO: implement calls_delay_30_two
  get calls_delay_30_two => throw UnimplementedError();

  @override
  // TODO: implement delay_30
  get delay_30 => throw UnimplementedError();

  @override
  // TODO: implement delay_60
  get delay_60 => throw UnimplementedError();

  @override
  // TODO: implement delay_90
  get delay_90 => throw UnimplementedError();

  @override
  // TODO: implement pre
  get pre => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement today
  get today => throw UnimplementedError();
}

@freezed
class District with _$District {
  const factory District({
    int? id,
    String? name,
    String? name_ru,
    String? name_uzc,
    String? code,
    String? region_code,
    dynamic created_at,
    dynamic updated_at,
    String? activate_date,
    dynamic deactivate_date,
    String? isActivate,
  }) = _District;

  factory District.fromJson(Map<String, dynamic> json) =>
      _$DistrictFromJson(json);

  @override
  // TODO: implement activate_date
  String? get activate_date => throw UnimplementedError();

  @override
  // TODO: implement code
  String? get code => throw UnimplementedError();

  @override
  // TODO: implement created_at
  get created_at => throw UnimplementedError();

  @override
  // TODO: implement deactivate_date
  get deactivate_date => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement isActivate
  String? get isActivate => throw UnimplementedError();

  @override
  // TODO: implement name
  String? get name => throw UnimplementedError();

  @override
  // TODO: implement name_ru
  String? get name_ru => throw UnimplementedError();

  @override
  // TODO: implement name_uzc
  String? get name_uzc => throw UnimplementedError();

  @override
  // TODO: implement region_code
  String? get region_code => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement updated_at
  get updated_at => throw UnimplementedError();
}

@freezed
class Region with _$Region {
  const factory Region({
    int? id,
    String? name,
    String? name_ru,
    dynamic created_at,
    dynamic updated_at,
    String? code,
    dynamic is_active,
    dynamic active_date,
  }) = _Region;

  factory Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);

  @override
  // TODO: implement active_date
  get active_date => throw UnimplementedError();

  @override
  // TODO: implement code
  String? get code => throw UnimplementedError();

  @override
  // TODO: implement created_at
  get created_at => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement is_active
  get is_active => throw UnimplementedError();

  @override
  // TODO: implement name
  String? get name => throw UnimplementedError();

  @override
  // TODO: implement name_ru
  String? get name_ru => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement updated_at
  get updated_at => throw UnimplementedError();
}

class ActReconciliationModel {
  final int id;
  final String reasonByAgent;

  ActReconciliationModel({required this.id, required this.reasonByAgent});

  factory ActReconciliationModel.fromJson(Map<String, dynamic> json) {
    return ActReconciliationModel(
      id: json['id'],
      reasonByAgent: json['reason_by_agent'],
    );
  }
}
