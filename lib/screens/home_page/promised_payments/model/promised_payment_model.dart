class PromisedPaymentModel {
  final int? clientId;
  final int? contractId;
  final String? contractNumber;
  final String? contractAmount;
  final String? totalPaidAmount;
  final String? currentBalanceAmount;
  final String? overdueAmount;
  final String? dateTimes;
  final String? totalPayments;
  final String? remainingDebt;

  PromisedPaymentModel({
    this.clientId,
    this.contractId,
    this.contractNumber,
    this.contractAmount,
    this.totalPaidAmount,
    this.currentBalanceAmount,
    this.overdueAmount,
    this.dateTimes,
    this.totalPayments,
    this.remainingDebt,
  });

  factory PromisedPaymentModel.fromJson(Map<String, dynamic> json) {
    return PromisedPaymentModel(
      clientId: json['client_id'],
      contractId: json['contract_id'],
      contractNumber: json['contract_number'],
      contractAmount: json['contract_amount'],
      totalPaidAmount: json['total_paid_amount'],
      currentBalanceAmount: json['current_balance_amount'],
      overdueAmount: json['overdue_amount'],
      dateTimes: json['date_times'],
      totalPayments: json['total_payments'],
      remainingDebt: json['remaining_debt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'contract_id': contractId,
      'contract_number': contractNumber,
      'contract_amount': contractAmount,
      'total_paid_amount': totalPaidAmount,
      'current_balance_amount': currentBalanceAmount,
      'overdue_amount': overdueAmount,
      'date_times': dateTimes,
      'total_payments': totalPayments,
      'remaining_debt': remainingDebt,
    };
  }
}
