import '../model/tree_action_model.dart';
import '../model/tree_action_selection.dart';

/// Tree Actions BLoC Events
abstract class TreeActionsEvent {}

/// Initialize the tree actions with client data
class TreeActionsInitialize extends TreeActionsEvent {
  final int clientId;
  final int? contractId;
  final String? contractNumber;
  final int companyId;

  TreeActionsInitialize({
    required this.clientId,
    this.contractId,
    this.contractNumber,
    required this.companyId,
  });
}

/// Change the selected sheet type (tab)
class TreeActionsSelectSheetType extends TreeActionsEvent {
  final SheetType sheetType;

  TreeActionsSelectSheetType(this.sheetType);
}

/// Select Level 1 item (Type)
class TreeActionsSelectLevel1 extends TreeActionsEvent {
  final TreeActionItem item;

  TreeActionsSelectLevel1(this.item);
}

/// Select Level 2 item (Status)
class TreeActionsSelectLevel2 extends TreeActionsEvent {
  final TreeActionItem item;

  TreeActionsSelectLevel2(this.item);
}

/// Select Level 3 item (SubStatus)
class TreeActionsSelectLevel3 extends TreeActionsEvent {
  final TreeActionItem item;

  TreeActionsSelectLevel3(this.item);
}

/// Select simple status (for Sheet 2 - outgoing negative)
class TreeActionsSelectSimpleStatus extends TreeActionsEvent {
  final SimpleStatusItem item;

  TreeActionsSelectSimpleStatus(this.item);
}

/// Update visit details (for Sheet 4 - successful visit)
class TreeActionsUpdateVisitAddress extends TreeActionsEvent {
  final String addressId;
  final String addressName;

  TreeActionsUpdateVisitAddress({
    required this.addressId,
    required this.addressName,
  });
}

/// Update notification type (for Sheet 4)
class TreeActionsUpdateNotificationType extends TreeActionsEvent {
  final String notificationId;
  final String notificationName;

  TreeActionsUpdateNotificationType({
    required this.notificationId,
    required this.notificationName,
  });
}

/// Update comment
class TreeActionsUpdateComment extends TreeActionsEvent {
  final String comment;

  TreeActionsUpdateComment(this.comment);
}

/// Update promise date (for promise statuses)
class TreeActionsUpdatePromiseDate extends TreeActionsEvent {
  final DateTime? promiseDate;

  TreeActionsUpdatePromiseDate(this.promiseDate);
}

/// Update extra phone numbers (for extra_numbers statuses)
class TreeActionsUpdateExtraPhoneNumbers extends TreeActionsEvent {
  final List<String>? extraPhoneNumbers;

  TreeActionsUpdateExtraPhoneNumbers(this.extraPhoneNumbers);
}

/// Submit the selection
class TreeActionsSubmit extends TreeActionsEvent {}

/// Clear current selection
class TreeActionsClearSelection extends TreeActionsEvent {}

/// Reset entire form
class TreeActionsReset extends TreeActionsEvent {}

/// Navigate to next step
class TreeActionsNextStep extends TreeActionsEvent {}

/// Navigate to previous step
class TreeActionsPreviousStep extends TreeActionsEvent {}

/// Navigate to specific step
class TreeActionsGoToStep extends TreeActionsEvent {
  final int step;

  TreeActionsGoToStep(this.step);
}
