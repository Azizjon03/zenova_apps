import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../../services/storage_service.dart';
import '../model/check_record_model.dart';
import '../repository/sent_checks_repository.dart';

// States for SentChecksCubit
abstract class SentChecksState {}

class SentChecksInitial extends SentChecksState {}

class SentChecksLoading extends SentChecksState {}

class SentChecksSuccess extends SentChecksState {
  final List<CheckRecordModel> checks;
  SentChecksSuccess({required this.checks});
}

class SentChecksError extends SentChecksState {
  final String message;
  SentChecksError({required this.message});
}

class SentChecksCubit extends Cubit<PagingController<int, CheckRecordModel>> {
  final SentChecksRepository repository;
  final StorageService _storageService = StorageService();
  static const int pageSize = 10;

  // Filter parameters
  String? currentStartDate;
  String? currentEndDate;
  String? currentContractNumber;
  String currentManagerStatus = 'pending';
  int? currentAgentId;
  int? currentCompanyId;

  SentChecksCubit(this.repository) : super(PagingController(firstPageKey: 1)) {
    // Set default date range to current month
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    currentStartDate = _formatDate(firstDayOfMonth);
    currentEndDate = _formatDate(lastDayOfMonth);

    // Load agentId and then set up page listener
    _initializeAgentId();
  }

  Future<void> _initializeAgentId() async {
    final user = await _storageService.getUser();

    if (user != null && user['id'] != null) {
      currentAgentId = user['id'];
    }

    state.addPageRequestListener((pageKey) {
      fetchPage(pageKey: pageKey);
    });

    // Trigger first page fetch
    fetchPage(pageKey: 1);
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> fetchPage({required int pageKey}) async {
    try {
      final newItems = await repository.fetchSentChecks(
        page: pageKey,
        agentId: currentAgentId,
        startDate: currentStartDate,
        endDate: currentEndDate,
        contractNumber: currentContractNumber,
        managerStatus: currentManagerStatus,
        companyId: currentCompanyId,
      );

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

  Future<void> updateSearchParams({
    String? startDate,
    String? endDate,
    String? contractNumber,
    String? managerStatus,
    int? agentId,
    int? companyId,
  }) async {
    print(
      "Updating search params - status: $managerStatus, "
      "startDate: $startDate, endDate: $endDate",
    );

    if (startDate != null) currentStartDate = startDate;
    if (endDate != null) currentEndDate = endDate;
    if (contractNumber != null) currentContractNumber = contractNumber;
    if (managerStatus != null) currentManagerStatus = managerStatus;
    if (agentId != null) currentAgentId = agentId;
    if (companyId != null) currentCompanyId = companyId;

    state.refresh();
  }

  Future<void> updateManagerStatus(String status) async {
    print("Updating manager status to: $status");
    currentManagerStatus = status;
    state.refresh();
  }

  Future<void> updateDateRange({
    required String startDate,
    required String endDate,
  }) async {
    print("Updating date range: $startDate to $endDate");
    currentStartDate = startDate;
    currentEndDate = endDate;
    state.refresh();
  }

  Future<void> clearFilters() async {
    print("Clearing all filters");
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    currentStartDate = _formatDate(firstDayOfMonth);
    currentEndDate = _formatDate(lastDayOfMonth);
    currentContractNumber = null;
    currentAgentId = null;
    currentCompanyId = null;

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
