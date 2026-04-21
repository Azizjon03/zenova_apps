import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../model/promised_payment_model.dart';
import '../repository/promised_payments_repository.dart';

// States for PromisedPaymentsCubit
abstract class PromisedPaymentsState {}

class PromisedPaymentsInitial extends PromisedPaymentsState {}

class PromisedPaymentsLoading extends PromisedPaymentsState {}

class PromisedPaymentsSuccess extends PromisedPaymentsState {
  final List<PromisedPaymentModel> payments;
  PromisedPaymentsSuccess({required this.payments});
}

class PromisedPaymentsError extends PromisedPaymentsState {
  final String message;
  PromisedPaymentsError({required this.message});
}

class PromisedPaymentsCubit
    extends Cubit<PagingController<int, PromisedPaymentModel>> {
  final PromisedPaymentsRepository repository;
  static const int pageSize = 10;
  String? currentPaymentDate;

  PromisedPaymentsCubit(this.repository)
    : super(PagingController(firstPageKey: 1)) {
    state.addPageRequestListener((pageKey) {
      fetchPage(pageKey: pageKey);
    });
  }

  Future<void> fetchPage({required int pageKey}) async {
    try {
      print("Fetching page $pageKey with date filter: $currentPaymentDate");

      final newItems = await repository.fetchPromisedPayments(
        page: pageKey,
        paymentDate: currentPaymentDate,
      );

      print("Received ${newItems.length} items for page $pageKey");

      final isLastPage = newItems.length < pageSize;

      if (isLastPage) {
        state.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + 1;
        state.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print("Error fetching page $pageKey: $error");
      state.error = error;
    }
  }

  Future<void> updateSearchParams({String? paymentDate}) async {
    print("Updating search params with date: $paymentDate");
    currentPaymentDate = paymentDate;
    state.refresh();
  }

  Future<void> refresh() async {
    state.refresh();
  }

  @override
  Future<void> close() {
    state.dispose();
    return super.close();
  }
}
