import 'tree_action_selection.dart';

/// Visit Details Model
/// Used for Sheet 4 (Successful Visit) - Hybrid structure
/// Contains: Address selection + Notification type + File uploads + Tree selection

class VisitDetailsModel {
  final String? selectedAddressId;
  final String? selectedAddressName;
  final String? notificationTypeId;
  final String? notificationTypeName;
  final List<String> uploadedFiles;
  final TreeActionSelection? treeSelection;

  VisitDetailsModel({
    this.selectedAddressId,
    this.selectedAddressName,
    this.notificationTypeId,
    this.notificationTypeName,
    this.uploadedFiles = const [],
    this.treeSelection,
  });

  VisitDetailsModel copyWith({
    String? selectedAddressId,
    String? selectedAddressName,
    String? notificationTypeId,
    String? notificationTypeName,
    List<String>? uploadedFiles,
    TreeActionSelection? treeSelection,
  }) {
    return VisitDetailsModel(
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      selectedAddressName: selectedAddressName ?? this.selectedAddressName,
      notificationTypeId: notificationTypeId ?? this.notificationTypeId,
      notificationTypeName: notificationTypeName ?? this.notificationTypeName,
      uploadedFiles: uploadedFiles ?? this.uploadedFiles,
      treeSelection: treeSelection ?? this.treeSelection,
    );
  }

  Map<String, dynamic> toJson() => {
        'selected_address_id': selectedAddressId,
        'selected_address_name': selectedAddressName,
        'notification_type_id': notificationTypeId,
        'notification_type_name': notificationTypeName,
        'uploaded_files': uploadedFiles,
        if (treeSelection != null) 'tree_selection': treeSelection!.toJson(),
      };

  factory VisitDetailsModel.fromJson(Map<String, dynamic> json) {
    return VisitDetailsModel(
      selectedAddressId: json['selected_address_id'] as String?,
      selectedAddressName: json['selected_address_name'] as String?,
      notificationTypeId: json['notification_type_id'] as String?,
      notificationTypeName: json['notification_type_name'] as String?,
      uploadedFiles: json['uploaded_files'] != null
          ? List<String>.from(json['uploaded_files'])
          : [],
      treeSelection: json['tree_selection'] != null
          ? TreeActionSelection.fromJson(json['tree_selection'])
          : null,
    );
  }

  bool get isAddressSelected => selectedAddressId != null;
  bool get isNotificationSelected => notificationTypeId != null;
  bool get hasFiles => uploadedFiles.isNotEmpty;

  @override
  String toString() =>
      'VisitDetailsModel(address: $selectedAddressName, notification: $notificationTypeName, files: ${uploadedFiles.length})';
}

/// Address Option for Sheet 4
class AddressOption {
  final String id;
  final String name;

  AddressOption({required this.id, required this.name});

  factory AddressOption.fromJson(Map<String, dynamic> json) {
    return AddressOption(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Notification Type Option for Sheet 4
class NotificationTypeOption {
  final String id;
  final String name;

  NotificationTypeOption({required this.id, required this.name});

  factory NotificationTypeOption.fromJson(Map<String, dynamic> json) {
    return NotificationTypeOption(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
