import 'dart:convert';

/// Sheet Types Enum
/// Represents the 5 Excel sheets
enum SheetType {
  incomingCall, // Sheet 1: Входящий звонок
  outgoingNegative, // Sheet 2: Исходящий негативный
  outgoingPositive, // Sheet 3: Исходящий позитивный
  successfulVisit, // Sheet 4: Успешный выезд
  unsuccessfulVisit, // Sheet 5: Безуспешный выезд
}

/// Extension for SheetType
extension SheetTypeExtension on SheetType {
  String get translationKey {
    switch (this) {
      case SheetType.incomingCall:
        return 'tree_action_incoming_call';
      case SheetType.outgoingNegative:
        return 'tree_action_outgoing_negative';
      case SheetType.outgoingPositive:
        return 'tree_action_outgoing_positive';
      case SheetType.successfulVisit:
        return 'tree_action_successful_visit';
      case SheetType.unsuccessfulVisit:
        return 'tree_action_unsuccessful_visit';
    }
  }

  bool get isSimpleList => this == SheetType.outgoingNegative;
  bool get isHybrid => this == SheetType.successfulVisit;
  bool get isTreeView =>
      this == SheetType.incomingCall ||
      this == SheetType.outgoingPositive ||
      this == SheetType.unsuccessfulVisit;
}

/// Tree Action Selection Model
/// Represents the final selection made by user
/// Stored in local database for sync
class TreeActionSelection {
  final int? id;
  final int clientId;
  final int? contractId;
  final String? contractNumber;
  final int companyId;
  final SheetType sheetType;
  final String? level1Id;
  final String? level1Name;
  final String? level2Id;
  final String? level2Name;
  final String? level3Id;
  final String? level3Name;
  final String? note;
  final String? comment;
  final double? latitude;
  final double? longitude;
  final List<String>? filePaths;
  final String? selectedAddressId;
  final String? selectedAddressName;
  final String? notificationTypeId;
  final String? notificationTypeName;
  final DateTime? promiseDate;
  final List<String>? extraPhoneNumbers;
  final DateTime createdAt;
  final int isSynced;

  TreeActionSelection({
    this.id,
    required this.clientId,
    this.contractId,
    this.contractNumber,
    required this.companyId,
    required this.sheetType,
    this.level1Id,
    this.level1Name,
    this.level2Id,
    this.level2Name,
    this.level3Id,
    this.level3Name,
    this.note,
    this.comment,
    this.latitude,
    this.longitude,
    this.filePaths,
    this.selectedAddressId,
    this.selectedAddressName,
    this.notificationTypeId,
    this.notificationTypeName,
    this.promiseDate,
    this.extraPhoneNumbers,
    required this.createdAt,
    this.isSynced = 0,
  });

  factory TreeActionSelection.fromJson(Map<String, dynamic> json) {
    return TreeActionSelection(
      id: json['id'] as int?,
      clientId: json['client_id'] as int,
      contractId: json['contract_id'] as int?,
      contractNumber: json['contract_number'] as String?,
      companyId: (json['company_id'] as int?) ?? 0,
      sheetType: SheetType.values[json['sheet_type'] as int],
      level1Id: json['level1_id'] as String?,
      level1Name: json['level1_name'] as String?,
      level2Id: json['level2_id'] as String?,
      level2Name: json['level2_name'] as String?,
      level3Id: json['level3_id'] as String?,
      level3Name: json['level3_name'] as String?,
      note: json['note'] as String?,
      comment: json['comment'] as String?,
      latitude: json['latitude'] as double?,
      longitude: json['longitude'] as double?,
      filePaths: json['file_paths'] != null
          ? List<String>.from(jsonDecode(json['file_paths'] as String))
          : null,
      selectedAddressId: json['selected_address_id'] as String?,
      selectedAddressName: json['selected_address_name'] as String?,
      notificationTypeId: json['notification_type_id'] as String?,
      notificationTypeName: json['notification_type_name'] as String?,
      promiseDate: json['promise_date'] != null
          ? DateTime.parse(json['promise_date'] as String)
          : null,
      extraPhoneNumbers: json['extra_phone_numbers'] != null
          ? [json['extra_phone_numbers'] as String]
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      isSynced: json['is_synced'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'client_id': clientId,
        'contract_id': contractId,
        'contract_number': contractNumber,
        'company_id': companyId,
        'sheet_type': sheetType.index,
        'level1_id': level1Id,
        'level1_name': level1Name,
        'level2_id': level2Id,
        'level2_name': level2Name,
        'level3_id': level3Id,
        'level3_name': level3Name,
        'note': note,
        'comment': comment,
        'latitude': latitude,
        'longitude': longitude,
        'file_paths': filePaths != null ? jsonEncode(filePaths) : null,
        'selected_address_id': selectedAddressId,
        'selected_address_name': selectedAddressName,
        'notification_type_id': notificationTypeId,
        'notification_type_name': notificationTypeName,
        'promise_date': promiseDate != null
            ? '${promiseDate!.day.toString().padLeft(2, '0')}-${promiseDate!.month.toString().padLeft(2, '0')}-${promiseDate!.year} ${promiseDate!.hour.toString().padLeft(2, '0')}:${promiseDate!.minute.toString().padLeft(2, '0')}'
            : null,
        'extra_phone_numbers': (extraPhoneNumbers != null &&
                extraPhoneNumbers!.isNotEmpty)
            ? extraPhoneNumbers!.first
            : null,
        'created_at': createdAt.toIso8601String(),
        'is_synced': isSynced,
      };

  /// Build selection summary for display
  String get selectionSummary {
    final parts = <String>[];
    if (level1Name != null) parts.add(level1Name!);
    if (level2Name != null) parts.add(level2Name!);
    if (level3Name != null) parts.add(level3Name!);
    return parts.join(' → ');
  }

  /// Copy with method for updating fields
  TreeActionSelection copyWith({
    int? id,
    int? clientId,
    int? contractId,
    String? contractNumber,
    int? companyId,
    SheetType? sheetType,
    String? level1Id,
    String? level1Name,
    String? level2Id,
    String? level2Name,
    String? level3Id,
    String? level3Name,
    String? note,
    String? comment,
    double? latitude,
    double? longitude,
    List<String>? filePaths,
    String? selectedAddressId,
    String? selectedAddressName,
    String? notificationTypeId,
    String? notificationTypeName,
    DateTime? promiseDate,
    List<String>? extraPhoneNumbers,
    DateTime? createdAt,
    int? isSynced,
    bool clearPromiseDate = false,
    bool clearExtraPhoneNumbers = false,
  }) {
    return TreeActionSelection(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      contractId: contractId ?? this.contractId,
      contractNumber: contractNumber ?? this.contractNumber,
      companyId: companyId ?? this.companyId,
      sheetType: sheetType ?? this.sheetType,
      level1Id: level1Id ?? this.level1Id,
      level1Name: level1Name ?? this.level1Name,
      level2Id: level2Id ?? this.level2Id,
      level2Name: level2Name ?? this.level2Name,
      level3Id: level3Id ?? this.level3Id,
      level3Name: level3Name ?? this.level3Name,
      note: note ?? this.note,
      comment: comment ?? this.comment,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      filePaths: filePaths ?? this.filePaths,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      selectedAddressName: selectedAddressName ?? this.selectedAddressName,
      notificationTypeId: notificationTypeId ?? this.notificationTypeId,
      notificationTypeName: notificationTypeName ?? this.notificationTypeName,
      promiseDate:
          clearPromiseDate ? null : (promiseDate ?? this.promiseDate),
      extraPhoneNumbers: clearExtraPhoneNumbers
          ? null
          : (extraPhoneNumbers ?? this.extraPhoneNumbers),
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  String toString() =>
      'TreeActionSelection(id: $id, sheetType: $sheetType, selection: $selectionSummary)';
}
