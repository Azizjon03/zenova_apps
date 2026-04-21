import 'package:legal_mobile/helper/api_helper.dart';

class ContractModel {
  final int id;
  final String contractNumber;
  final String? startDate;
  final String? amount;
  final String? currentDelay;
  final String? totalDebt;
  final int? delayDays;

  ContractModel({
    required this.id,
    required this.contractNumber,
    this.startDate,
    this.amount,
    this.currentDelay,
    this.totalDebt,
    this.delayDays,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    return ContractModel(
      id: json['id'] ?? 0,
      contractNumber: json['contract_number'] ?? '',
      startDate: json['start_date'],
      amount: json['amount']?.toString(),
      currentDelay: json['current_delay']?.toString(),
      totalDebt: json['total_debt']?.toString(),
      delayDays: json['delay_days'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contract_number': contractNumber,
      'start_date': startDate,
      'amount': amount,
      'current_delay': currentDelay,
      'total_debt': totalDebt,
      'delay_days': delayDays,
    };
  }
}

class CheckRecordModel {
  final int id;
  final int clientId;
  final int contractId;
  final String checkPath;
  final int agentId;
  final String? paymentType;
  final String? paymentAt;
  final String receivedAt;
  final String createdAt;
  final String updatedAt;
  final String managerStatus;
  final String? managerComment;
  final String? manager;
  final Map<String, dynamic> client;
  final ContractModel? contract;

  CheckRecordModel({
    required this.id,
    required this.clientId,
    required this.contractId,
    required this.checkPath,
    required this.agentId,
    this.paymentType,
    this.paymentAt,
    required this.receivedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.managerStatus,
    this.managerComment,
    required this.client,
    this.contract,
    this.manager,
  });

  factory CheckRecordModel.fromJson(Map<String, dynamic> json) {
    return CheckRecordModel(
      id: json['id'] ?? 0,
      clientId: json['client_id'] ?? 0,
      contractId: json['contract_id'] ?? 0,
      checkPath: json['check_path'] ?? '',
      agentId: json['agent_id'] ?? 0,
      paymentType: json['payment_type']?.toString(),
      paymentAt: json['payment_at']?.toString(),
      receivedAt: json['received_at'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      managerStatus: json['manager_status'] ?? 'pending',
      managerComment: json['manager_comment']?.toString(),
      manager: json['manager'] is Map
          ? json['manager']['name']?.toString()
          : json['manager']?.toString(),
      client: json['client'] ?? {},
      contract: json['contract'] != null
          ? ContractModel.fromJson(json['contract'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'contract_id': contractId,
      'check_path': checkPath,
      'agent_id': agentId,
      'payment_type': paymentType,
      'payment_at': paymentAt,
      'received_at': receivedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'manager_status': managerStatus,
      'manager_comment': managerComment,
      'manager': manager,
      'client': client,
      'contract': contract?.toJson(),
    };
  }

  // Helper methods to extract client and contract information
  String get clientName => client['name'] ?? '';
  String get clientFullName => client['full_name'] ?? clientName;

  // Contract helper methods
  String get contractNumber => contract?.contractNumber ?? '';
  String get contractStartDate => contract?.startDate ?? '';
  String get contractAmount => contract?.amount ?? '';
  String get contractCurrentDelay => contract?.currentDelay ?? '';
  String get contractTotalDebt => contract?.totalDebt ?? '';
  String get contractDelayDays => contract?.delayDays?.toString() ?? '';

  // Check image URL
  String get checkImageUrl {
    if (checkPath.isEmpty) return '';
    return "${ApiHelper.dataBaseUrl}/storage/app/public/$checkPath";
  }
}
