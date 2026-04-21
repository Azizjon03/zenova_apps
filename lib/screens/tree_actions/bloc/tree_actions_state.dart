import '../model/tree_action_model.dart';
import '../model/tree_action_selection.dart';
import '../model/visit_details_model.dart';

/// Tree Actions BLoC States
abstract class TreeActionsState {}

/// Initial state
class TreeActionsInitial extends TreeActionsState {}

/// Loading state
class TreeActionsLoading extends TreeActionsState {}

/// Ready state with all data loaded
class TreeActionsReady extends TreeActionsState {
  final int clientId;
  final int? contractId;
  final String? contractNumber;
  final int companyId;
  final SheetType? selectedSheetType;

  // Wizard step tracking
  final int currentStep;

  // Tree data
  final List<TreeActionItem> level1Items;
  final List<TreeActionItem>? level2Items;
  final List<TreeActionItem>? level3Items;

  // Selected items
  final TreeActionItem? selectedLevel1;
  final TreeActionItem? selectedLevel2;
  final TreeActionItem? selectedLevel3;

  // For simple list (Sheet 2)
  final SimpleStatusItem? selectedSimpleStatus;

  // For hybrid form (Sheet 4)
  final VisitDetailsModel? visitDetails;

  // Comment
  final String? comment;

  // Promise date (for promise statuses)
  final DateTime? promiseDate;

  // Extra phone numbers (for extra_numbers statuses)
  final List<String>? extraPhoneNumbers;

  // Can submit flag
  final bool canSubmit;

  TreeActionsReady({
    required this.clientId,
    this.contractId,
    this.contractNumber,
    required this.companyId,
    this.selectedSheetType,
    this.currentStep = 0,
    required this.level1Items,
    this.level2Items,
    this.level3Items,
    this.selectedLevel1,
    this.selectedLevel2,
    this.selectedLevel3,
    this.selectedSimpleStatus,
    this.visitDetails,
    this.comment,
    this.promiseDate,
    this.extraPhoneNumbers,
    this.canSubmit = false,
  });

  /// Get total steps based on sheet type and selected path
  /// Dynamic calculation - skips Level3 if selected Level2 is a leaf node
  int get totalSteps {
    if (selectedSheetType == null) return 1; // Only type selection

    switch (selectedSheetType!) {
      case SheetType.incomingCall:
      case SheetType.outgoingPositive:
        // Check if Level2 is selected and has no children (leaf node)
        if (selectedLevel2 != null && selectedLevel2!.isLeaf) {
          return 4; // Type → Level1 → Level2 → Confirm (skip Level3)
        }
        // Check if Level1 is selected and has no children (leaf node)
        if (selectedLevel1 != null && selectedLevel1!.isLeaf) {
          return 3; // Type → Level1 → Confirm (skip Level2 and Level3)
        }
        return 5; // Type → Level1 → Level2 → Level3 → Confirm
      case SheetType.outgoingNegative:
        return 3; // Type → Simple list → Confirm
      case SheetType.successfulVisit:
        // Check if Level2 is selected and has no children (leaf node)
        if (selectedLevel2 != null && selectedLevel2!.isLeaf) {
          return 6; // Type → Address → Notification → L1 → L2 → Confirm
        }
        // Check if Level1 is selected and has no children (leaf node)
        if (selectedLevel1 != null && selectedLevel1!.isLeaf) {
          return 5; // Type → Address → Notification → L1 → Confirm
        }
        return 7; // Type → Address → Notification → L1 → L2 → L3 → Confirm
      case SheetType.unsuccessfulVisit:
        return 3; // Type → Simple list → Confirm
    }
  }

  /// Check if current step is complete and can continue
  bool get canContinue {
    if (selectedSheetType == null) return false;

    switch (selectedSheetType!) {
      case SheetType.incomingCall:
      case SheetType.outgoingPositive:
        switch (currentStep) {
          case 0:
            return true; // Type already selected
          case 1:
            return selectedLevel1 != null;
          case 2:
            // If Level1 is leaf, this is confirm step
            if (selectedLevel1?.isLeaf == true) return true;
            return selectedLevel2 != null;
          case 3:
            // If Level2 is leaf, this is confirm step
            if (selectedLevel2?.isLeaf == true) return true;
            return selectedLevel3 != null;
          case 4:
            return true; // Confirm step
          default:
            return false;
        }
      case SheetType.outgoingNegative:
        switch (currentStep) {
          case 0:
            return true;
          case 1:
            return selectedSimpleStatus != null;
          case 2:
            return true;
          default:
            return false;
        }
      case SheetType.successfulVisit:
        switch (currentStep) {
          case 0:
            return true; // Type selected
          case 1:
            return visitDetails?.selectedAddressId != null;
          case 2:
            return visitDetails?.notificationTypeId != null;
          case 3:
            return selectedLevel1 != null;
          case 4:
            // If Level1 is leaf, this is confirm step
            if (selectedLevel1?.isLeaf == true) return true;
            return selectedLevel2 != null;
          case 5:
            // If Level2 is leaf, this is confirm step
            if (selectedLevel2?.isLeaf == true) return true;
            return selectedLevel3 != null;
          case 6:
            return true; // Confirm step
          default:
            return false;
        }
      case SheetType.unsuccessfulVisit:
        switch (currentStep) {
          case 0:
            return true;
          case 1:
            return selectedSimpleStatus != null;
          case 2:
            return true;
          default:
            return false;
        }
    }
  }

  /// Check if on last step
  bool get isLastStep => currentStep == totalSteps - 1;

  /// Check if on first step
  bool get isFirstStep => currentStep == 0;

  /// Copy with method for immutable state updates
  TreeActionsReady copyWith({
    SheetType? selectedSheetType,
    int? currentStep,
    List<TreeActionItem>? level1Items,
    List<TreeActionItem>? level2Items,
    List<TreeActionItem>? level3Items,
    TreeActionItem? selectedLevel1,
    TreeActionItem? selectedLevel2,
    TreeActionItem? selectedLevel3,
    SimpleStatusItem? selectedSimpleStatus,
    VisitDetailsModel? visitDetails,
    String? comment,
    DateTime? promiseDate,
    List<String>? extraPhoneNumbers,
    bool? canSubmit,
    // Use these to explicitly clear values
    bool clearSheetType = false,
    bool clearLevel2Items = false,
    bool clearLevel3Items = false,
    bool clearSelectedLevel1 = false,
    bool clearSelectedLevel2 = false,
    bool clearSelectedLevel3 = false,
    bool clearSelectedSimpleStatus = false,
    bool clearVisitDetails = false,
    bool clearComment = false,
    bool clearPromiseDate = false,
    bool clearExtraPhoneNumbers = false,
  }) {
    return TreeActionsReady(
      clientId: clientId,
      contractId: contractId,
      contractNumber: contractNumber,
      companyId: companyId,
      selectedSheetType:
          clearSheetType ? null : (selectedSheetType ?? this.selectedSheetType),
      currentStep: currentStep ?? this.currentStep,
      level1Items: level1Items ?? this.level1Items,
      level2Items: clearLevel2Items ? null : (level2Items ?? this.level2Items),
      level3Items: clearLevel3Items ? null : (level3Items ?? this.level3Items),
      selectedLevel1:
          clearSelectedLevel1 ? null : (selectedLevel1 ?? this.selectedLevel1),
      selectedLevel2:
          clearSelectedLevel2 ? null : (selectedLevel2 ?? this.selectedLevel2),
      selectedLevel3:
          clearSelectedLevel3 ? null : (selectedLevel3 ?? this.selectedLevel3),
      selectedSimpleStatus: clearSelectedSimpleStatus
          ? null
          : (selectedSimpleStatus ?? this.selectedSimpleStatus),
      visitDetails:
          clearVisitDetails ? null : (visitDetails ?? this.visitDetails),
      comment: clearComment ? null : (comment ?? this.comment),
      promiseDate:
          clearPromiseDate ? null : (promiseDate ?? this.promiseDate),
      extraPhoneNumbers: clearExtraPhoneNumbers
          ? null
          : (extraPhoneNumbers ?? this.extraPhoneNumbers),
      canSubmit: canSubmit ?? this.canSubmit,
    );
  }

  /// Get selection summary text
  String get selectionSummary {
    final parts = <String>[];
    if (selectedLevel1 != null) parts.add(selectedLevel1!.name);
    if (selectedLevel2 != null) parts.add(selectedLevel2!.name);
    if (selectedLevel3 != null) parts.add(selectedLevel3!.name);
    if (selectedSimpleStatus != null) parts.add(selectedSimpleStatus!.name);
    return parts.join(' → ');
  }

  /// Check if any selection is made
  bool get hasSelection =>
      selectedLevel1 != null ||
      selectedLevel2 != null ||
      selectedLevel3 != null ||
      selectedSimpleStatus != null;
}

/// Submitting state
class TreeActionsSubmitting extends TreeActionsState {}

/// Success state
class TreeActionsSuccess extends TreeActionsState {
  final String message;
  final bool savedLocally;

  TreeActionsSuccess({
    this.message = 'tree_action_saved',
    this.savedLocally = false,
  });
}

/// Failure state
class TreeActionsFailure extends TreeActionsState {
  final String error;

  TreeActionsFailure({required this.error});
}
