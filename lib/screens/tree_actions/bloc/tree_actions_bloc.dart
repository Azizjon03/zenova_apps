import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/api_helper.dart';
import '../../../helper/db_helper.dart';
import '../../../services/storage_service.dart';
import '../data/tree_actions_data.dart';
import '../model/tree_action_model.dart';
import '../model/tree_action_selection.dart';
import '../model/visit_details_model.dart';
import 'tree_actions_event.dart';
import 'tree_actions_state.dart';

/// Tree Actions BLoC
/// Manages state for the Tree Actions feature
class TreeActionsBloc extends Bloc<TreeActionsEvent, TreeActionsState> {
  final DatabaseHelperTreeActions _databaseHelper;

  TreeActionsBloc({DatabaseHelperTreeActions? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelperTreeActions.instance,
      super(TreeActionsInitial()) {
    on<TreeActionsInitialize>(_onInitialize);
    on<TreeActionsSelectSheetType>(_onSelectSheetType);
    on<TreeActionsSelectLevel1>(_onSelectLevel1);
    on<TreeActionsSelectLevel2>(_onSelectLevel2);
    on<TreeActionsSelectLevel3>(_onSelectLevel3);
    on<TreeActionsSelectSimpleStatus>(_onSelectSimpleStatus);
    on<TreeActionsUpdateVisitAddress>(_onUpdateVisitAddress);
    on<TreeActionsUpdateNotificationType>(_onUpdateNotificationType);
    on<TreeActionsUpdateComment>(_onUpdateComment);
    on<TreeActionsUpdatePromiseDate>(_onUpdatePromiseDate);
    on<TreeActionsUpdateExtraPhoneNumbers>(_onUpdateExtraPhoneNumbers);
    on<TreeActionsSubmit>(_onSubmit);
    on<TreeActionsClearSelection>(_onClearSelection);
    on<TreeActionsReset>(_onReset);
    on<TreeActionsNextStep>(_onNextStep);
    on<TreeActionsPreviousStep>(_onPreviousStep);
    on<TreeActionsGoToStep>(_onGoToStep);
  }

  /// Initialize with client data
  void _onInitialize(
    TreeActionsInitialize event,
    Emitter<TreeActionsState> emit,
  ) {
    emit(TreeActionsLoading());

    // Start at step 0 - type selection (no sheet type selected)
    emit(
      TreeActionsReady(
        clientId: event.clientId,
        contractId: event.contractId,
        contractNumber: event.contractNumber,
        companyId: event.companyId,
        selectedSheetType: null,
        currentStep: 0,
        level1Items: const [],
      ),
    );
  }

  /// Handle sheet type selection
  void _onSelectSheetType(
    TreeActionsSelectSheetType event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    final data = TreeActionsData.getDataForSheetType(event.sheetType);
    final items = data.map((e) => TreeActionItem.fromJson(e)).toList();

    // For Sheet 4 (Successful Visit), initialize visit details
    VisitDetailsModel? visitDetails;
    if (event.sheetType == SheetType.successfulVisit) {
      visitDetails = VisitDetailsModel();
    }

    emit(
      TreeActionsReady(
        clientId: currentState.clientId,
        contractId: currentState.contractId,
        contractNumber: currentState.contractNumber,
        companyId: currentState.companyId,
        selectedSheetType: event.sheetType,
        currentStep: 1, // Advance to step 1 after type selection
        level1Items: items,
        visitDetails: visitDetails,
        canSubmit: false,
      ),
    );
  }

  /// Handle Level 1 selection
  void _onSelectLevel1(
    TreeActionsSelectLevel1 event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    final bool canSubmit = event.item.isLeaf;

    emit(
      currentState.copyWith(
        selectedLevel1: event.item,
        level2Items: event.item.children,
        clearLevel3Items: true,
        clearSelectedLevel2: true,
        clearSelectedLevel3: true,
        clearPromiseDate: true,
        clearExtraPhoneNumbers: true,
        canSubmit: canSubmit,
      ),
    );
  }

  /// Handle Level 2 selection
  void _onSelectLevel2(
    TreeActionsSelectLevel2 event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    final bool canSubmit = event.item.isLeaf;

    emit(
      currentState.copyWith(
        selectedLevel2: event.item,
        level3Items: event.item.children,
        clearSelectedLevel3: true,
        clearPromiseDate: true,
        clearExtraPhoneNumbers: true,
        canSubmit: canSubmit,
      ),
    );
  }

  /// Handle Level 3 selection
  void _onSelectLevel3(
    TreeActionsSelectLevel3 event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(currentState.copyWith(selectedLevel3: event.item, canSubmit: true));
  }

  /// Handle simple status selection (Sheet 2)
  void _onSelectSimpleStatus(
    TreeActionsSelectSimpleStatus event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(
      currentState.copyWith(selectedSimpleStatus: event.item, canSubmit: true),
    );
  }

  /// Handle visit address update (Sheet 4)
  void _onUpdateVisitAddress(
    TreeActionsUpdateVisitAddress event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    final updatedDetails = (currentState.visitDetails ?? VisitDetailsModel())
        .copyWith(
          selectedAddressId: event.addressId,
          selectedAddressName: event.addressName,
        );

    emit(
      currentState.copyWith(
        visitDetails: updatedDetails,
        canSubmit: _canSubmitVisit(updatedDetails, currentState),
      ),
    );
  }

  /// Handle notification type update (Sheet 4)
  void _onUpdateNotificationType(
    TreeActionsUpdateNotificationType event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    final updatedDetails = (currentState.visitDetails ?? VisitDetailsModel())
        .copyWith(
          notificationTypeId: event.notificationId,
          notificationTypeName: event.notificationName,
        );

    emit(
      currentState.copyWith(
        visitDetails: updatedDetails,
        canSubmit: _canSubmitVisit(updatedDetails, currentState),
      ),
    );
  }

  /// Check if Sheet 4 can be submitted
  bool _canSubmitVisit(VisitDetailsModel details, TreeActionsReady state) {
    return details.isAddressSelected && details.isNotificationSelected;
  }

  /// Handle comment update
  void _onUpdateComment(
    TreeActionsUpdateComment event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(currentState.copyWith(comment: event.comment));
  }

  /// Handle promise date update
  void _onUpdatePromiseDate(
    TreeActionsUpdatePromiseDate event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(
      currentState.copyWith(
        promiseDate: event.promiseDate,
        clearPromiseDate: event.promiseDate == null,
      ),
    );
  }

  /// Handle extra phone numbers update
  void _onUpdateExtraPhoneNumbers(
    TreeActionsUpdateExtraPhoneNumbers event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(
      currentState.copyWith(
        extraPhoneNumbers: event.extraPhoneNumbers,
        clearExtraPhoneNumbers:
            event.extraPhoneNumbers == null || event.extraPhoneNumbers!.isEmpty,
      ),
    );
  }

  /// Extract last 9 digits from phone number or return default
  String _extractLast9Digits(List<String>? phoneNumbers) {
    const defaultPhone = '001234567';

    if (phoneNumbers == null || phoneNumbers.isEmpty) {
      return defaultPhone;
    }

    final phone = phoneNumbers.first;
    // Remove all non-digit characters
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.isEmpty) {
      return defaultPhone;
    }

    // Get last 9 digits
    if (digitsOnly.length >= 9) {
      return digitsOnly.substring(digitsOnly.length - 9);
    }

    return digitsOnly;
  }

  /// Handle form submission
  Future<void> _onSubmit(
    TreeActionsSubmit event,
    Emitter<TreeActionsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    // Cannot submit without a sheet type selected
    if (currentState.selectedSheetType == null) {
      emit(TreeActionsFailure(error: 'Please select a type first'));
      return;
    }

    // Check if promise date is required but not provided
    final isPromiseStatus =
        currentState.selectedLevel2?.id.contains('promise') ?? false;
    if (isPromiseStatus && currentState.promiseDate == null) {
      emit(TreeActionsFailure(error: 'promise_date_required'));
      return;
    }

    emit(TreeActionsSubmitting());

    // Create selection object before try block so it's accessible in catch
    final selection = TreeActionSelection(
      clientId: currentState.clientId,
      contractId: currentState.contractId,
      contractNumber: currentState.contractNumber,
      companyId: currentState.companyId,
      sheetType: currentState.selectedSheetType!,
      level1Id:
          currentState.selectedLevel1?.id ??
          currentState.selectedSimpleStatus?.id,
      level1Name:
          currentState.selectedLevel1?.name ??
          currentState.selectedSimpleStatus?.name,
      level2Id: currentState.selectedLevel2?.id,
      level2Name: currentState.selectedLevel2?.name,
      level3Id: currentState.selectedLevel3?.id,
      level3Name: currentState.selectedLevel3?.name,
      note:
          currentState.selectedLevel3?.note ??
          currentState.selectedLevel2?.note ??
          currentState.selectedLevel1?.note,
      comment: currentState.comment,
      selectedAddressId: currentState.visitDetails?.selectedAddressId,
      selectedAddressName: currentState.visitDetails?.selectedAddressName,
      notificationTypeId: currentState.visitDetails?.notificationTypeId,
      notificationTypeName: currentState.visitDetails?.notificationTypeName,
      promiseDate: currentState.promiseDate,
      extraPhoneNumbers: [_extractLast9Digits(currentState.extraPhoneNumbers)],
      filePaths: currentState.visitDetails?.uploadedFiles,
      createdAt: DateTime.now(),
      isSynced: 0,
    );

    // Step 1: Save to local database first
    final int localId;
    try {
      localId = await _databaseHelper.insertSelection(selection);
    } catch (dbError) {
      emit(TreeActionsFailure(error: 'local_save_error'));
      emit(currentState);
      return;
    }

    try {
      // Get user from local storage
      final user = await StorageService().getUser();
      final userId = user?['id'];

      // Build body for API
      // Default start_date to today if not provided
      final now = DateTime.now();
      final startDate = selection.promiseDate ?? now;
      final formattedStartDate =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')} ${startDate.hour.toString().padLeft(2, '0')}:${startDate.minute.toString().padLeft(2, '0')}:00';

      // Default description to null if comment is empty
      final description =
          (selection.comment != null && selection.comment!.isNotEmpty)
          ? selection.comment
          : null;

      // For simple lists (unsuccessfulVisit, outgoingNegative), use level1Name as task_type
      // For tree data, use level2Name
      final taskType = selection.level2Name ?? selection.level1Name;

      // Debug log
      print('=== TreeActions Debug ===');
      print('sheetType: ${selection.sheetType}');
      print('selectedLevel1: ${currentState.selectedLevel1?.name}');
      print('selectedLevel2: ${currentState.selectedLevel2?.name}');
      print('selectedSimpleStatus: ${currentState.selectedSimpleStatus?.name}');
      print('level1Name: ${selection.level1Name}');
      print('level2Name: ${selection.level2Name}');
      print('taskType: $taskType');
      print('========================');

      // Helper to get value or null if empty
      String? nullIfEmpty(String? value) =>
          (value != null && value.isNotEmpty) ? value : null;

      final body = <String, dynamic>{
        'task_type': taskType,
        'start_date': formattedStartDate,
        'sub_task': nullIfEmpty(selection.level3Name),
        'type': selection.sheetType.name,
        'phone_owner_type_id': TreeActionsData.getPhoneOwnerTypeApiId(
          selection.level1Id,
        ),
        'phone_number': nullIfEmpty(selection.extraPhoneNumbers?.first),
        'client_id': selection.clientId,
        'contract_id': selection.contractId,
        'company_id': currentState.companyId,
        'originator_type': 'user',
        'originator_user_id': userId,
        'originator_external_id': null,
        'user_id': userId,
        'address_type': nullIfEmpty(selection.selectedAddressId),
        'notification_type': nullIfEmpty(selection.notificationTypeId),
      };

      // Only add description if it has a value
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }

      // Debug: Print API body
      print('=== API Body ===');
      print(body);
      print('================');

      // Step 2: Try to send to API
      final apiHelper = ApiHelper();
      final response = await apiHelper.post('/calls/tasks/create', body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // API success - delete from local database
        await _databaseHelper.deleteSelection(localId);
        emit(TreeActionsSuccess(savedLocally: false));
      } else {
        // API failed but saved locally - show success with local save message
        emit(
          TreeActionsSuccess(
            message: 'tree_action_saved_locally',
            savedLocally: true,
          ),
        );
      }
    } catch (error) {
      // Network or other error - data is already saved locally
      // Show success with local save message
      emit(
        TreeActionsSuccess(
          message: 'tree_action_saved_locally',
          savedLocally: true,
        ),
      );
    }
  }

  /// Handle clear selection
  void _onClearSelection(
    TreeActionsClearSelection event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    emit(
      currentState.copyWith(
        clearSelectedLevel1: true,
        clearSelectedLevel2: true,
        clearSelectedLevel3: true,
        clearSelectedSimpleStatus: true,
        clearLevel2Items: true,
        clearLevel3Items: true,
        clearComment: true,
        clearPromiseDate: true,
        clearExtraPhoneNumbers: true,
        canSubmit: false,
      ),
    );
  }

  /// Handle reset
  void _onReset(TreeActionsReset event, Emitter<TreeActionsState> emit) {
    emit(TreeActionsInitial());
  }

  /// Handle next step navigation
  void _onNextStep(TreeActionsNextStep event, Emitter<TreeActionsState> emit) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    // Don't go beyond last step
    if (currentState.currentStep >= currentState.totalSteps - 1) return;

    // Check if current step is complete
    if (!currentState.canContinue) return;

    emit(currentState.copyWith(currentStep: currentState.currentStep + 1));
  }

  /// Handle previous step navigation
  void _onPreviousStep(
    TreeActionsPreviousStep event,
    Emitter<TreeActionsState> emit,
  ) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    // Don't go before first step
    if (currentState.currentStep <= 0) return;

    // If going back from step 1 to step 0, clear sheet type
    if (currentState.currentStep == 1) {
      emit(
        currentState.copyWith(
          currentStep: 0,
          clearSheetType: true,
          clearSelectedLevel1: true,
          clearSelectedLevel2: true,
          clearSelectedLevel3: true,
          clearSelectedSimpleStatus: true,
          clearVisitDetails: true,
          clearLevel2Items: true,
          clearLevel3Items: true,
          level1Items: const [],
        ),
      );
      return;
    }

    emit(currentState.copyWith(currentStep: currentState.currentStep - 1));
  }

  /// Handle go to specific step
  void _onGoToStep(TreeActionsGoToStep event, Emitter<TreeActionsState> emit) {
    final currentState = state;
    if (currentState is! TreeActionsReady) return;

    // Only allow going to completed steps or current step
    if (event.step > currentState.currentStep) return;
    if (event.step < 0) return;

    emit(currentState.copyWith(currentStep: event.step));
  }
}
