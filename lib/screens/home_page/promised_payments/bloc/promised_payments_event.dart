abstract class PromisedPaymentsEvent {}

class LoadPromisedPayments extends PromisedPaymentsEvent {}

class LoadMorePromisedPayments extends PromisedPaymentsEvent {}

class FilterPromisedPaymentsByDate extends PromisedPaymentsEvent {
  final String? paymentDate;

  FilterPromisedPaymentsByDate(this.paymentDate);
}

class RefreshPromisedPayments extends PromisedPaymentsEvent {}
