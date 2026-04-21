import 'package:flutter/material.dart';
import '../model/tree_action_selection.dart';

/// Hardcoded data for Tree Actions feature
/// Based on StatusMapProvider structure
/// All names are translation keys
class TreeActionsData {
  /// Sheet 1, 3, 4: Tree data for calls and visits
  /// Type (7) → Status → SubStatus
  static final List<Map<String, dynamic>> incomingCallData = [
    // 1. Клиент (4 statuses)
    {
      'id': 'type_client',
      'name': 'type_client',
      'children': [
        {
          'id': 'status_client_promise',
          'name': 'status_promise',
          'children': [
            {'id': 'sub_client_full', 'name': 'sub_full'},
            {'id': 'sub_client_partial', 'name': 'sub_partial'},
          ],
        },
        {'id': 'status_client_refuse_pay', 'name': 'status_refuse_pay'},
        {'id': 'status_client_refuse_talk', 'name': 'status_refuse_talk'},
        {'id': 'status_client_hangup', 'name': 'status_hangup'},
        {'id': 'status_client_contract_fraud', 'name': 'status_contract_fraud'},
        {'id': 'status_client_disabled', 'name': 'status_client_unwell_disabled'},
        {'id': 'status_client_difficult', 'name': 'status_client_difficult_situation'},
      ],
    },
    // 2. Родственник (8 statuses)
    {
      'id': 'type_relative',
      'name': 'type_relative',
      'children': [
        {
          'id': 'status_rel_promise',
          'name': 'status_promise',
          'children': [
            {'id': 'sub_rel_full', 'name': 'sub_full'},
            {'id': 'sub_rel_partial', 'name': 'sub_partial'},
          ],
        },
        {'id': 'status_rel_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_rel_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_rel_dead', 'name': 'status_client_dead'},
        {'id': 'status_rel_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_rel_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_rel_addict', 'name': 'status_client_addict'},
        {'id': 'status_rel_disabled', 'name': 'status_client_unwell_disabled'},
      ],
    },
    // 3. Сосед
    {
      'id': 'type_neighbor',
      'name': 'type_neighbor',
      'children': [
        {'id': 'status_neigh_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_neigh_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_neigh_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_neigh_dead', 'name': 'status_client_dead'},
        {'id': 'status_neigh_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_neigh_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_neigh_addict', 'name': 'status_client_addict'},
      ],
    },
    // 4. Коллега
    {
      'id': 'type_colleague',
      'name': 'type_colleague',
      'children': [
        {'id': 'status_coll_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_coll_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_coll_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_coll_dead', 'name': 'status_client_dead'},
        {'id': 'status_coll_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_coll_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_coll_addict', 'name': 'status_client_addict'},
      ],
    },
    // 5. 3-е лицо знающее должника
    {
      'id': 'type_third',
      'name': 'type_third_party',
      'children': [
        {'id': 'status_third_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_third_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_third_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_third_dead', 'name': 'status_client_dead'},
        {'id': 'status_third_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_third_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_third_addict', 'name': 'status_client_addict'},
      ],
    },
    // 6. Махалля
    {
      'id': 'type_mahalla',
      'name': 'type_mahalla',
      'children': [
        {
          'id': 'status_mah_dont_know_debtor',
          'name': 'status_dont_know_debtor',
        },
        {
          'id': 'status_mah_extra_numbers',
          'name': 'status_gave_extra_numbers',
          'note': 'extra_numbers_note',
        },
        {'id': 'status_mah_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_mah_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_mah_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_mah_dead', 'name': 'status_client_dead'},
        {'id': 'status_mah_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_mah_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_mah_addict', 'name': 'status_client_addict'},
      ],
    },
    // 7. Участковый
    {
      'id': 'type_police',
      'name': 'type_police',
      'children': [
        {
          'id': 'status_police_dont_know_debtor',
          'name': 'status_dont_know_debtor',
        },
        {
          'id': 'status_police_extra_numbers',
          'name': 'status_gave_extra_numbers',
          'note': 'extra_numbers_note',
        },
        {'id': 'status_police_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_police_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_police_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_police_dead', 'name': 'status_client_dead'},
        {'id': 'status_police_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_police_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_police_addict', 'name': 'status_client_addict'},
      ],
    },
  ];

  /// Sheet 2: Outgoing Negative - Simple 1-level list
  /// 8 items only - NO hierarchy
  static final List<Map<String, dynamic>> outgoingNegativeData = [
    {'id': 'neg_1', 'name': 'neg_voicemail'},
    {'id': 'neg_2', 'name': 'neg_hangup'},
    {'id': 'neg_3', 'name': 'neg_dropped'},
    {'id': 'neg_4', 'name': 'neg_no_answer'},
    {'id': 'neg_5', 'name': 'neg_silence'},
    {'id': 'neg_6', 'name': 'neg_invalid_number'},
    {'id': 'neg_7', 'name': 'neg_phone_off'},
    {'id': 'neg_8', 'name': 'neg_wrong_number'},
  ];

  /// Sheet 3: Outgoing Positive - 3-level tree
  /// Same structure as Sheet 1
  static List<Map<String, dynamic>> get outgoingPositiveData =>
      incomingCallData;

  /// Sheet 4: Successful Visit Tree Data
  /// Same as incomingCallData but WITHOUT status_client_hangup for type_client
  static final List<Map<String, dynamic>> successfulVisitTreeData = [
    // 1. Клиент (3 statuses - NO hangup)
    {
      'id': 'type_client',
      'name': 'type_client',
      'children': [
        {
          'id': 'status_client_promise',
          'name': 'status_promise',
          'children': [
            {'id': 'sub_client_full', 'name': 'sub_full'},
            {'id': 'sub_client_partial', 'name': 'sub_partial'},
          ],
        },
        {'id': 'status_client_refuse_pay', 'name': 'status_refuse_pay'},
        {'id': 'status_client_refuse_talk', 'name': 'status_refuse_talk'},
        // status_client_hangup is hidden for successful visit
        {'id': 'status_client_contract_fraud', 'name': 'status_contract_fraud'},
        {'id': 'status_client_disabled', 'name': 'status_client_unwell_disabled'},
        {'id': 'status_client_difficult', 'name': 'status_client_difficult_situation'},
      ],
    },
    // 2. Родственник
    {
      'id': 'type_relative',
      'name': 'type_relative',
      'children': [
        {
          'id': 'status_rel_promise',
          'name': 'status_promise',
          'children': [
            {'id': 'sub_rel_full', 'name': 'sub_full'},
            {'id': 'sub_rel_partial', 'name': 'sub_partial'},
          ],
        },
        {'id': 'status_rel_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_rel_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_rel_dead', 'name': 'status_client_dead'},
        {'id': 'status_rel_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_rel_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_rel_addict', 'name': 'status_client_addict'},
        {'id': 'status_rel_disabled', 'name': 'status_client_unwell_disabled'},
      ],
    },
    // 3. Сосед
    {
      'id': 'type_neighbor',
      'name': 'type_neighbor',
      'children': [
        {'id': 'status_neigh_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_neigh_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_neigh_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_neigh_dead', 'name': 'status_client_dead'},
        {'id': 'status_neigh_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_neigh_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_neigh_addict', 'name': 'status_client_addict'},
      ],
    },
    // 4. Коллега
    {
      'id': 'type_colleague',
      'name': 'type_colleague',
      'children': [
        {'id': 'status_coll_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_coll_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_coll_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_coll_dead', 'name': 'status_client_dead'},
        {'id': 'status_coll_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_coll_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_coll_addict', 'name': 'status_client_addict'},
      ],
    },
    // 5. 3-е лицо знающее должника
    {
      'id': 'type_third',
      'name': 'type_third_party',
      'children': [
        {'id': 'status_third_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_third_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_third_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_third_dead', 'name': 'status_client_dead'},
        {'id': 'status_third_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_third_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_third_addict', 'name': 'status_client_addict'},
      ],
    },
    // 6. Махалля
    {
      'id': 'type_mahalla',
      'name': 'type_mahalla',
      'children': [
        {
          'id': 'status_mah_dont_know_debtor',
          'name': 'status_dont_know_debtor',
        },
        {
          'id': 'status_mah_extra_numbers',
          'name': 'status_gave_extra_numbers',
          'note': 'extra_numbers_note',
        },
        {'id': 'status_mah_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_mah_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_mah_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_mah_dead', 'name': 'status_client_dead'},
        {'id': 'status_mah_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_mah_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_mah_addict', 'name': 'status_client_addict'},
      ],
    },
    // 7. Участковый
    {
      'id': 'type_police',
      'name': 'type_police',
      'children': [
        {
          'id': 'status_police_dont_know_debtor',
          'name': 'status_dont_know_debtor',
        },
        {
          'id': 'status_police_extra_numbers',
          'name': 'status_gave_extra_numbers',
          'note': 'extra_numbers_note',
        },
        {'id': 'status_police_dont_know', 'name': 'status_dont_know'},
        {'id': 'status_police_cant_pass', 'name': 'status_cant_pass_info'},
        {'id': 'status_police_will_pass', 'name': 'status_will_pass_info'},
        {'id': 'status_police_dead', 'name': 'status_client_dead'},
        {'id': 'status_police_abroad', 'name': 'status_client_abroad'},
        {'id': 'status_police_homeless', 'name': 'status_client_homeless'},
        {'id': 'status_police_addict', 'name': 'status_client_addict'},
      ],
    },
  ];

  /// Sheet 4: Successful Visit - Hybrid
  /// Section 1: Address + Notification + Files
  /// Section 2: Tree data (without client hangup status)
  static final Map<String, dynamic> successfulVisitConfig = {
    'addressOptions': [
      {'id': 'addr_reg', 'name': 'addr_registration'},
      {'id': 'addr_live', 'name': 'addr_residence'},
      {'id': 'addr_work', 'name': 'addr_work'},
    ],
    'notificationTypes': [
      {'id': 'notif_personal', 'name': 'notif_personal'},
      {'id': 'notif_refused', 'name': 'notif_refused'},
      {'id': 'notif_left', 'name': 'notif_left'},
    ],
    'fileTypes': [
      {'id': 'file_audio', 'name': 'file_audio', 'icon': 'mic'},
      {'id': 'file_check', 'name': 'file_check', 'icon': 'receipt'},
      {'id': 'file_photo', 'name': 'file_photo', 'icon': 'photo_camera'},
    ],
    'treeData': successfulVisitTreeData,
  };

  /// Sheet 5: Unsuccessful Visit - Simple list
  /// Only 3 items
  static final List<Map<String, dynamic>> unsuccessfulVisitData = [
    {'id': 'unsuc_1', 'name': 'unsuc_nobody_lives'},
    {'id': 'unsuc_2', 'name': 'unsuc_nobody_answered'},
    {'id': 'unsuc_3', 'name': 'unsuc_address_not_found'},
  ];

  /// Sheet type metadata for tab bar
  static final List<SheetTypeInfo> sheetTypes = [
    SheetTypeInfo(
      type: SheetType.incomingCall,
      translationKey: 'tree_action_incoming_call',
      icon: Icons.phone_callback,
    ),
    SheetTypeInfo(
      type: SheetType.outgoingNegative,
      translationKey: 'tree_action_outgoing_negative',
      icon: Icons.phone_missed,
    ),
    SheetTypeInfo(
      type: SheetType.outgoingPositive,
      translationKey: 'tree_action_outgoing_positive',
      icon: Icons.phone_forwarded,
    ),
    SheetTypeInfo(
      type: SheetType.successfulVisit,
      translationKey: 'tree_action_successful_visit',
      icon: Icons.check_circle,
    ),
    SheetTypeInfo(
      type: SheetType.unsuccessfulVisit,
      translationKey: 'tree_action_unsuccessful_visit',
      icon: Icons.cancel,
    ),
  ];

  /// Get data for specific sheet type
  static List<Map<String, dynamic>> getDataForSheetType(SheetType type) {
    switch (type) {
      case SheetType.incomingCall:
        return incomingCallData;
      case SheetType.outgoingNegative:
        return outgoingNegativeData;
      case SheetType.outgoingPositive:
        return outgoingPositiveData;
      case SheetType.successfulVisit:
        return successfulVisitConfig['treeData'] as List<Map<String, dynamic>>;
      case SheetType.unsuccessfulVisit:
        return unsuccessfulVisitData;
    }
  }

  /// API ID mapping for phone owner types
  /// Maps internal string IDs to API numeric IDs
  static const Map<String, int> phoneOwnerTypeApiIds = {
    'type_client': 17, // Клиент
    'type_relative': 17, // Родственник
    'type_neighbor': 7, // Сосед
    'type_colleague': 18, // Коллега
    'type_third': 19, // 3-е лицо знающее должника
    'type_mahalla': 26, // Махалля
    'type_police': 22, // Участковый
  };

  /// Get API ID for phone owner type
  /// Returns null if not found
  static int? getPhoneOwnerTypeApiId(String? typeId) {
    if (typeId == null) return null;
    return phoneOwnerTypeApiIds[typeId];
  }
}

/// Sheet Type Info for UI
class SheetTypeInfo {
  final SheetType type;
  final String translationKey;
  final IconData icon;

  const SheetTypeInfo({
    required this.type,
    required this.translationKey,
    required this.icon,
  });
}
