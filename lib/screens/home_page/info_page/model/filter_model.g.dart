// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FilterModel _$FilterModelFromJson(Map<String, dynamic> json) => _FilterModel(
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => Data.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FilterModelToJson(_FilterModel instance) =>
    <String, dynamic>{'data': instance.data};

_Data _$DataFromJson(Map<String, dynamic> json) => _Data(
  id: (json['id'] as num?)?.toInt(),
  contract_id: (json['contract_id'] as num?)?.toInt(),
  agent_id: (json['agent_id'] as num?)?.toInt(),
  region_id: json['region_id'] as String?,
  district_id: json['district_id'] as String?,
  approved_by: (json['approved_by'] as num?)?.toInt(),
  reason_by_agent: json['reason_by_agent'] as String?,
  comment_by_agent: json['comment_by_agent'],
  comment_by_approver: json['comment_by_approver'] as String?,
  status: json['status'] as String?,
  created_at: json['created_at'] as String?,
  updated_at: json['updated_at'] as String?,
  contract: json['contract'] == null
      ? null
      : Contract.fromJson(json['contract'] as Map<String, dynamic>),
  region: json['region'] == null
      ? null
      : Region.fromJson(json['region'] as Map<String, dynamic>),
  district: json['district'] == null
      ? null
      : District.fromJson(json['district'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DataToJson(_Data instance) => <String, dynamic>{
  'id': instance.id,
  'contract_id': instance.contract_id,
  'agent_id': instance.agent_id,
  'region_id': instance.region_id,
  'district_id': instance.district_id,
  'approved_by': instance.approved_by,
  'reason_by_agent': instance.reason_by_agent,
  'comment_by_agent': instance.comment_by_agent,
  'comment_by_approver': instance.comment_by_approver,
  'status': instance.status,
  'created_at': instance.created_at,
  'updated_at': instance.updated_at,
  'contract': instance.contract,
  'region': instance.region,
  'district': instance.district,
};

_Contract _$ContractFromJson(Map<String, dynamic> json) => _Contract(
  id: (json['id'] as num?)?.toInt(),
  client_id: (json['client_id'] as num?)?.toInt(),
  company_id: (json['company_id'] as num?)?.toInt(),
  contract_number: json['contract_number'] as String?,
  start_date: json['start_date'] as String?,
  end_date: json['end_date'] as String?,
  contract_term: json['contract_term'] as String?,
  monthly_debt: json['monthly_debt'] as String?,
  contract_amount: json['contract_amount'] as String?,
  pre_pay: json['pre_pay'] as String?,
  total_paid_amount: json['total_paid_amount'] as String?,
  payment_date: (json['payment_date'] as num?)?.toInt(),
  balance_amount: json['balance_amount'] as String?,
  current_balance_bmount: json['current_balance_bmount'] as String?,
  overdue_amount: json['overdue_amount'] as String?,
  partner: json['partner'] as String?,
  partner_branch_id: (json['partner_branch_id'] as num?)?.toInt(),
  partner_branch: json['partner_branch'] as String?,
  underwriter: json['underwriter'] as String?,
  overdue_stage: json['overdue_stage'] as String?,
  overdue_time: (json['overdue_time'] as num?)?.toInt(),
  last_payment_time: json['last_payment_time'] as String?,
  created_at: json['created_at'],
  updated_at: json['updated_at'] as String?,
  is_debtor: (json['is_debtor'] as num?)?.toInt(),
  is_ended: (json['is_ended'] as num?)?.toInt(),
  contract_status: json['contract_status'] as String?,
  is_sud: (json['is_sud'] as num?)?.toInt(),
  costs: json['costs'] as String?,
  states: json['states'] == null
      ? null
      : States.fromJson(json['states'] as Map<String, dynamic>),
  contractCosts: (json['contractCosts'] as List<dynamic>?)
      ?.map((e) => ContractCost.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ContractToJson(_Contract instance) => <String, dynamic>{
  'id': instance.id,
  'client_id': instance.client_id,
  'company_id': instance.company_id,
  'contract_number': instance.contract_number,
  'start_date': instance.start_date,
  'end_date': instance.end_date,
  'contract_term': instance.contract_term,
  'monthly_debt': instance.monthly_debt,
  'contract_amount': instance.contract_amount,
  'pre_pay': instance.pre_pay,
  'total_paid_amount': instance.total_paid_amount,
  'payment_date': instance.payment_date,
  'balance_amount': instance.balance_amount,
  'current_balance_bmount': instance.current_balance_bmount,
  'overdue_amount': instance.overdue_amount,
  'partner': instance.partner,
  'partner_branch_id': instance.partner_branch_id,
  'partner_branch': instance.partner_branch,
  'underwriter': instance.underwriter,
  'overdue_stage': instance.overdue_stage,
  'overdue_time': instance.overdue_time,
  'last_payment_time': instance.last_payment_time,
  'created_at': instance.created_at,
  'updated_at': instance.updated_at,
  'is_debtor': instance.is_debtor,
  'is_ended': instance.is_ended,
  'contract_status': instance.contract_status,
  'is_sud': instance.is_sud,
  'costs': instance.costs,
  'states': instance.states,
  'contractCosts': instance.contractCosts,
};

_ContractCost _$ContractCostFromJson(Map<String, dynamic> json) =>
    _ContractCost(
      id: (json['id'] as num?)?.toInt(),
      contract_id: (json['contract_id'] as num?)?.toInt(),
      name: json['name'] as String?,
      amount: json['amount'] as String?,
      paid_amount: json['paid_amount'] as String?,
      status: json['status'] as String?,
      description: json['description'],
      created_at: json['created_at'] as String?,
      updated_at: json['updated_at'] as String?,
      originator_type: json['originator_type'] as String?,
      originator_id: json['originator_id'] as String?,
    );

Map<String, dynamic> _$ContractCostToJson(_ContractCost instance) =>
    <String, dynamic>{
      'id': instance.id,
      'contract_id': instance.contract_id,
      'name': instance.name,
      'amount': instance.amount,
      'paid_amount': instance.paid_amount,
      'status': instance.status,
      'description': instance.description,
      'created_at': instance.created_at,
      'updated_at': instance.updated_at,
      'originator_type': instance.originator_type,
      'originator_id': instance.originator_id,
    };

_States _$StatesFromJson(Map<String, dynamic> json) => _States(
  today: json['today'],
  pre: json['pre'],
  delay_30: json['delay_30'],
  calls_delay_30_one: json['calls_delay_30_one'],
  calls_delay_30_two: json['calls_delay_30_two'],
  calls_delay_30_three: json['calls_delay_30_three'],
  delay_60: json['delay_60'],
  delay_90: json['delay_90'],
  call_payment: json['call_payment'],
);

Map<String, dynamic> _$StatesToJson(_States instance) => <String, dynamic>{
  'today': instance.today,
  'pre': instance.pre,
  'delay_30': instance.delay_30,
  'calls_delay_30_one': instance.calls_delay_30_one,
  'calls_delay_30_two': instance.calls_delay_30_two,
  'calls_delay_30_three': instance.calls_delay_30_three,
  'delay_60': instance.delay_60,
  'delay_90': instance.delay_90,
  'call_payment': instance.call_payment,
};

_District _$DistrictFromJson(Map<String, dynamic> json) => _District(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  name_ru: json['name_ru'] as String?,
  name_uzc: json['name_uzc'] as String?,
  code: json['code'] as String?,
  region_code: json['region_code'] as String?,
  created_at: json['created_at'],
  updated_at: json['updated_at'],
  activate_date: json['activate_date'] as String?,
  deactivate_date: json['deactivate_date'],
  isActivate: json['isActivate'] as String?,
);

Map<String, dynamic> _$DistrictToJson(_District instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'name_ru': instance.name_ru,
  'name_uzc': instance.name_uzc,
  'code': instance.code,
  'region_code': instance.region_code,
  'created_at': instance.created_at,
  'updated_at': instance.updated_at,
  'activate_date': instance.activate_date,
  'deactivate_date': instance.deactivate_date,
  'isActivate': instance.isActivate,
};

_Region _$RegionFromJson(Map<String, dynamic> json) => _Region(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  name_ru: json['name_ru'] as String?,
  created_at: json['created_at'],
  updated_at: json['updated_at'],
  code: json['code'] as String?,
  is_active: json['is_active'],
  active_date: json['active_date'],
);

Map<String, dynamic> _$RegionToJson(_Region instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'name_ru': instance.name_ru,
  'created_at': instance.created_at,
  'updated_at': instance.updated_at,
  'code': instance.code,
  'is_active': instance.is_active,
  'active_date': instance.active_date,
};
