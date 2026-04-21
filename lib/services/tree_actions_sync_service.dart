import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';

import '../helper/api_helper.dart';
import '../helper/db_helper.dart';
import '../screens/internet_check/internet_bloc.dart';
import '../screens/internet_check/internet_state.dart';
import '../screens/tree_actions/data/tree_actions_data.dart';
import '../screens/tree_actions/model/tree_action_selection.dart';
import 'fireBaseNotification.dart';
import 'storage_service.dart';

/// Sync Service for Tree Actions
/// Syncs pending tree action selections to the server every 5 minutes
class TreeActionsSyncService {
  static final TreeActionsSyncService _instance =
      TreeActionsSyncService._internal();
  factory TreeActionsSyncService() => _instance;
  TreeActionsSyncService._internal();

  late InternetCubit internetCubit;
  Timer? _sendTimer;
  Timer? _checkTimer;
  StreamSubscription? internetSubscription;
  bool _isInitialized = false;
  bool _isSending = false;

  final _databaseHelper = DatabaseHelperTreeActions.instance;
  final _apiHelper = ApiHelper();

  void init({required InternetCubit cubit}) {
    internetCubit = cubit;
    _isInitialized = true;
  }

  void start(BuildContext context) async {
    if (!_isInitialized) {
      print("❗ TreeActionsSyncService: Cubit init qilinmagan.");
      return;
    }

    final hasData = await _hasPendingSelections();
    if (!hasData) {
      print("📭 TreeActions: Bazada yuboriladigan ma'lumot yo'q.");
      return;
    }

    internetSubscription ??= internetCubit.stream.listen((state) {
      if (state is InternetConnected) {
        _startSending(context);
        _stopChecking();
      } else {
        _stopSending();
        _startChecking();
      }
    });

    if (internetCubit.state is InternetConnected) {
      _startSending(context);
    } else {
      _startChecking();
    }
  }

  void _startSending(BuildContext context) {
    _sendTimer?.cancel();
    // Send immediately first time
    _sendSelections(context);
    // Then every 5 minutes
    _sendTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _sendSelections(context),
    );
    print("📶 TreeActions: Internet bor — yuborish boshlandi.");
  }

  void _stopSending() {
    _sendTimer?.cancel();
    print("🛑 TreeActions: Yuborish to'xtatildi.");
  }

  void _startChecking() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _checkInternet(),
    );
    print("❌ TreeActions: Internet yo'q — tekshirish taymeri ishga tushdi.");
  }

  void _stopChecking() {
    _checkTimer?.cancel();
  }

  Future<void> _checkInternet() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.mobile ||
        connectivity == ConnectivityResult.wifi) {
      print("📡 TreeActions: Internet tiklandi.");
      internetCubit.emit(InternetConnected(connectivity));
    } else {
      print("🔁 TreeActions: Internet hali mavjud emas.");
    }
  }

  Future<void> _sendSelections(BuildContext context) async {
    if (_isSending) {
      print("⏳ TreeActions: Yuborish davom etmoqda.");
      return;
    }

    _isSending = true;

    try {
      final selections = await _databaseHelper.fetchUnsyncedSelections();

      if (selections.isEmpty) {
        print("✅ TreeActions: Barcha ma'lumotlar yuborilgan.");
        _sendTimer?.cancel();
        _isSending = false;
        return;
      }

      // Get user from storage
      final user = await StorageService().getUser();
      final userId = user?['id'];

      for (var selection in selections) {
        try {
          // Build body for API
          final body = _buildApiBody(selection, userId);

          print('╔══════════════════════════════════════════════════════════════╗');
          print('║      TREE ACTIONS SYNC - SENDING TO API                      ║');
          print('╠══════════════════════════════════════════════════════════════╣');
          print('║ Selection ID: ${selection.id}');
          print('║ Body: $body');
          print('╚══════════════════════════════════════════════════════════════╝');

          final response = await _apiHelper.post('/calls/tasks/create', body);

          if (response.statusCode == 200 || response.statusCode == 201) {
            // Parse and validate response body
            bool isApiSuccess = true;
            String? errorMessage;

            try {
              final responseBody = jsonDecode(response.body);
              // Check if response indicates an error
              if (responseBody is Map) {
                if (responseBody['error'] != null) {
                  isApiSuccess = false;
                  errorMessage = responseBody['error'].toString();
                } else if (responseBody['success'] == false) {
                  isApiSuccess = false;
                  errorMessage = responseBody['message']?.toString() ?? 'Unknown API error';
                }
              }
            } catch (parseError) {
              // If we can't parse the body, assume success based on status code
              print('⚠️ TreeActions: Response body parse xatolik: $parseError');
            }

            if (isApiSuccess) {
              // Success - mark as synced first, then delete
              print('✅ TreeActions: Selection ${selection.id} muvaffaqiyatli yuborildi.');

              // Null safety check for selection.id
              if (selection.id != null) {
                // First mark as synced to prevent duplicate submissions
                await _databaseHelper.markAsSynced(selection.id!);
                // Then delete the record
                try {
                  await _databaseHelper.deleteSelection(selection.id!);
                  print('🗑️ TreeActions: Selection ${selection.id} bazadan o\'chirildi.');
                } catch (deleteError) {
                  // If deletion fails, the record is still marked as synced
                  // so it won't be re-sent
                  print('⚠️ TreeActions: Selection ${selection.id} o\'chirishda xatolik, lekin synced: $deleteError');
                }
              }

              showLocalNotification(
                title: "Muvaffaqiyatli!",
                body: "✅ Tree Action yuborildi.",
              );
            } else {
              // API returned 200 but with error in body
              print('❌ TreeActions: Selection ${selection.id} API xatolik: $errorMessage');
              showLocalNotification(
                title: "Xatolik!",
                body: "❗ Tree Action: $errorMessage",
              );
            }
          } else {
            print('❌ TreeActions: Selection ${selection.id} yuborishda xatolik: ${response.statusCode}');
            showLocalNotification(
              title: "Xatolik!",
              body: "❗ Tree Action yuborishda xatolik: ${response.statusCode}",
            );
          }
        } catch (e) {
          print('❌ TreeActions: Selection ${selection.id} Exception: $e');
          showLocalNotification(
            title: "Xatolik!",
            body: "❗ Tree Action yuborishda xatolik: $e",
          );
        }
      }
    } catch (e) {
      print("❌ TreeActions: Yuborishda xatolik: $e");
    } finally {
      _isSending = false;
    }
  }

  /// Build API body from selection
  Map<String, dynamic> _buildApiBody(TreeActionSelection selection, dynamic userId) {
    // Default start_date to today if not provided
    final now = DateTime.now();
    final startDate = selection.promiseDate ?? now;
    final formattedStartDate = '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')} ${startDate.hour.toString().padLeft(2, '0')}:${startDate.minute.toString().padLeft(2, '0')}:00';

    // For simple lists (unsuccessfulVisit, outgoingNegative), use level1Name as task_type
    // For tree data, use level2Name
    final taskType = selection.level2Name ?? selection.level1Name;

    // Description should be null if not provided (API rejects empty string)
    final description = (selection.comment != null && selection.comment!.isNotEmpty)
        ? selection.comment
        : null;

    // Helper to get value or null if empty
    String? nullIfEmpty(String? value) =>
        (value != null && value.isNotEmpty) ? value : null;

    final body = <String, dynamic>{
      'task_type': taskType,
      'start_date': formattedStartDate,
      'sub_task': nullIfEmpty(selection.level3Name),
      'type': selection.sheetType.name,
      'phone_owner_type_id': TreeActionsData.getPhoneOwnerTypeApiId(selection.level1Id),
      'phone_number': selection.extraPhoneNumbers?.isNotEmpty == true
          ? selection.extraPhoneNumbers!.first
          : '001234567',
      'client_id': selection.clientId,
      'contract_id': selection.contractId,
      'company_id': selection.companyId,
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

    return body;
  }

  Future<bool> _hasPendingSelections() async {
    final count = await _databaseHelper.getUnsyncedCount();
    return count > 0;
  }

  void stop() {
    _sendTimer?.cancel();
    _checkTimer?.cancel();
    internetSubscription?.cancel();
    print("⛔ TreeActionsSyncService to'xtatildi.");
  }
}
