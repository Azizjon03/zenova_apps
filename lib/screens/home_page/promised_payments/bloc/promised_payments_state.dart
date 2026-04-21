import '../model/promised_payment_model.dart';

abstract class PromisedPaymentsState {}

class PromisedPaymentsInitial extends PromisedPaymentsState {}

class PromisedPaymentsLoading extends PromisedPaymentsState {}

class PromisedPaymentsSuccess extends PromisedPaymentsState {
  final List<PromisedPaymentModel> payments;
  final bool hasReachedMax;
  final int currentPage;

  PromisedPaymentsSuccess({
    required this.payments,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  PromisedPaymentsSuccess copyWith({
    List<PromisedPaymentModel>? payments,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return PromisedPaymentsSuccess(
      payments: payments ?? this.payments,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class PromisedPaymentsError extends PromisedPaymentsState {
  final String message;

  PromisedPaymentsError({required this.message});
}
