import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import '../helper/db_helper.dart';
import '../screens/internet_check/internet_bloc.dart';
import '../screens/internet_check/internet_state.dart';
import 'fireBaseNotification.dart';

class CheckSyncService {
  static final CheckSyncService _instance = CheckSyncService._internal();
  factory CheckSyncService() => _instance;
  CheckSyncService._internal();

  late InternetCubit internetCubit;
  Timer? _sendTimer;
  Timer? _checkTimer;
  StreamSubscription? internetSubscription;
  bool _isInitialized = false;
  bool _isSending = false;

  void init({required InternetCubit cubit}) {
    internetCubit = cubit;
    _isInitialized = true;
  }

  void start(BuildContext context) async {
    if (!_isInitialized) {
      print("❗ CheckSyncService: Cubit init qilinmagan.");
      return;
    }

    final hasData = await _hasPendingFiles();
    if (!hasData) {
      print("📭 Bazada yuboriladigan check fayl yo'q.");
      return;
    }

    internetSubscription ??= internetCubit.stream.listen((state) {
      if (state is InternetConnected) {
        sendAllChecksSequentially(context);
        _stopChecking();
      } else {
        _stopSending();
        _startChecking();
      }
    });

    if (internetCubit.state is InternetConnected) {
      sendAllChecksSequentially(context);
    } else {
      _startChecking();
    }
  }

  void _startSending(BuildContext context) {
    _sendTimer?.cancel();
    _sendTimer = Timer.periodic(
        const Duration(minutes: 10), (_) => _sendCheckFiles(context));
    print("📶 Internet bor — check fayllarini yuborish boshlandi.");
  }

  void _stopSending() {
    _sendTimer?.cancel();
    print("🛑 Check fayllarini yuborish to'xtatildi.");
  }

  void _startChecking() {
    _checkTimer?.cancel();
    _checkTimer =
        Timer.periodic(const Duration(minutes: 30), (_) => _checkInternet());
    print("❌ Internet yo'q — tekshirish taymeri ishga tushdi.");
  }

  void _stopChecking() {
    _checkTimer?.cancel();
  }

  Future<void> _checkInternet() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.mobile ||
        connectivity == ConnectivityResult.wifi) {
      print("📡 Internet tiklandi — Cubit emit qilinadi.");
      internetCubit.emit(InternetConnected(connectivity));
    } else {
      print("🔁 Internet hali mavjud emas.");
    }
  }

  Future<void> sendAllChecksSequentially(BuildContext context) async {
    if (_isSending) {
      print("⏳ Yuborish hali davom etmoqda — yangi yuborish bekor qilindi.");
      return;
    }
    _isSending = true;
    try {
      final dbHelper = DatabaseHelperCheckFiles.instance;
      var checkFiles = await dbHelper.fetchUnsyncedCheckFiles();
      while (checkFiles.isNotEmpty) {
        final checkFile = checkFiles.first;
        final imagePath = checkFile['image_path'];
        final file = File(imagePath);
        if (!await file.exists()) {
          print("❌ Fayl topilmadi: $imagePath");
          await dbHelper.deleteCheckFile(checkFile['id']);
          checkFiles = await dbHelper.fetchUnsyncedCheckFiles();
          continue;
        }
        try {
          final bytes = await file.readAsBytes();
          final base64Image = base64Encode(bytes);
          final api = ApiHelper();
          final response = await api.post(
            '/agents/client/${checkFile['client_id']}/upload_check',
            {
              'created_at': checkFile['created_at'],
              'contract_id': checkFile['contract_id'],
              'file': base64Image,
            },
          );
          if (response.statusCode == 200) {
            print('📤 Check fayl ${checkFile['id']} muvaffaqiyatli yuborildi.');
            showLocalNotification(
              title: "Check yuborildi!",
              body:
                  "✅ Check fayl client ${checkFile['client_id']} uchun yuborildi.",
            );
            await dbHelper.markAsSynced(checkFile['id']);
            print("✓ Check fayl ${checkFile['id']} sync qilindi.");
            checkFiles = await dbHelper.fetchUnsyncedCheckFiles();
            if (checkFiles.isNotEmpty) {
              print("⏳ Keyingi check 10 soniyadan so'ng yuboriladi...");
              await Future.delayed(const Duration(seconds: 10));
            }
          } else {
            print(
                "❌ Check fayl ${checkFile['id']} yuborishda xatolik: ${response.statusCode}");
            showLocalNotification(
              title: "Xatolik!",
              body:
                  "❗ Check fayl ${checkFile['id']} yuborishda xatolik: ${response.statusCode}",
            );
            break; // Xatolik bo'lsa, to'xtaydi
          }
        } catch (e) {
          print("❌ Check fayl ${checkFile['id']} yuborishda Exception: $e");
          showLocalNotification(
            title: "Xatolik!",
            body: "❗ Check fayl ${checkFile['id']} yuborishda xatolik: $e",
          );
          break; // Exception bo'lsa, to'xtaydi
        }
      }
      if (checkFiles.isEmpty) {
        print("✅ Barcha check fayllar yuborildi.");
      }
    } catch (e) {
      print("❌ Check fayllarini yuborishda xatolik: $e");
      showLocalNotification(
        title: "Xatolik!",
        body: "❗ Check fayllarini yuborishda xatolik: ${e.toString()}",
      );
    } finally {
      _isSending = false;
    }
  }

  Future<void> _sendCheckFiles(BuildContext context) async {
    if (_isSending) {
      print("⏳ Yuborish hali davom etmoqda — yangi yuborish bekor qilindi.");
      return;
    }

    _isSending = true;

    try {
      final dbHelper = DatabaseHelperCheckFiles.instance;
      final checkFiles = await dbHelper.fetchUnsyncedCheckFiles();

      if (checkFiles.isEmpty) {
        print("✅ Barcha check fayllar yuborilgan.");
        _sendTimer?.cancel();
        return;
      }

      // Upload only ONE file per sync request
      final checkFile = checkFiles.first;
      final imagePath = checkFile['image_path'];
      final file = File(imagePath);

      if (!await file.exists()) {
        print("❌ Fayl topilmadi: $imagePath");
        // Delete from database if file doesn't exist
        await dbHelper.deleteCheckFile(checkFile['id']);
        return;
      }

      try {
        // Convert image to base64
        final bytes = await file.readAsBytes();
        final base64Image = base64Encode(bytes);


        final api = ApiHelper();
        final response = await api.post(
          '/agents/client/${checkFile['client_id']}/upload_check',
          {
            'created_at': checkFile['created_at'],
            'contract_id': checkFile['contract_id'],
            'file': base64Image,
          },
        );

        if (response.statusCode == 200) {
          // ✅ Successfully uploaded
          print('📤 Check fayl ${checkFile['id']} muvaffaqiyatli yuborildi.');
          showLocalNotification(
            title: "Check yuborildi!",
            body:
                "✅ Check fayl client ${checkFile['client_id']} uchun yuborildi.",
          );
          await dbHelper.markAsSynced(checkFile['id']);
          print("✓ Check fayl ${checkFile['id']} sync qilindi.");
        } else {
          print(
              "❌ Check fayl ${checkFile['id']} yuborishda xatolik: ${response.statusCode}");
          showLocalNotification(
            title: "Xatolik!",
            body:
                "❗ Check fayl ${checkFile['id']} yuborishda xatolik: ${response.statusCode}",
          );
        }

        // Print all parameters except file for testing


      } catch (e) {
        print("❌ Check fayl ${checkFile['id']} yuborishda Exception: $e");
        showLocalNotification(
          title: "Xatolik!",
          body: "❗ Check fayl ${checkFile['id']} yuborishda xatolik: $e",
        );
      }
    } catch (e) {
      print("❌ Check fayllarini yuborishda xatolik: $e");
      showLocalNotification(
        title: "Xatolik!",
        body: "❗ Check fayllarini yuborishda xatolik: ${e.toString()}",
      );
    } finally {
      _isSending = false;
      // Stop the timer after uploading one file
      _sendTimer?.cancel();
    }
  }

  Future<bool> _hasPendingFiles() async {
    final dbHelper = DatabaseHelperCheckFiles.instance;
    final checkFiles = await dbHelper.fetchUnsyncedCheckFiles();
    return checkFiles.isNotEmpty;
  }

  void stop() {
    _sendTimer?.cancel();
    _checkTimer?.cancel();
    internetSubscription?.cancel();
    print("⛔ CheckSyncService to'xtatildi.");
  }

  Future<bool> fetchAudioRequiredStatus(List<int> contracts) async {
    try {
      final api = ApiHelper();
      final response = await api.get('/agents/client/upload_audio_is_required');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['result'] is List) {
          final List result = data['result'];
          print('result');
          print(result);
          print(contracts);
          for (final item in result) {

            if (contracts.contains(item['company_id']) && item['is_required'] == true) {
              return true; // Kamida bitta company_id va is_required true bo'lsa
            }
          }
        }
      }
      return false;
    } catch (e) {
      print('Audio required statusni olishda xatolik: $e');
      return false;
    }
  }
}
