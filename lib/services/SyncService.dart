import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:legal_mobile/Common/constant_message/constant_message.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import '../helper/db_helper.dart';
import '../screens/internet_check/internet_bloc.dart';
import '../screens/internet_check/internet_state.dart';
import 'fireBaseNotification.dart';

class SyncServiceThree {
  static final SyncServiceThree _instance = SyncServiceThree._internal();
  factory SyncServiceThree() => _instance;
  SyncServiceThree._internal();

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
      print("❗ SyncServiceThree: Cubit init qilinmagan.");
      return;
    }

    final hasData = await _hasPendingForms();
    if (!hasData) {
      print("📭 Bazada yuboriladigan forma yo‘q.");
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
    _sendTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _sendForms(context),
    );
    print("📶 Internet bor — forma yuborish boshlandi.");
  }

  void _stopSending() {
    _sendTimer?.cancel();
    print("🛑 Forma yuborish to‘xtatildi.");
  }

  void _startChecking() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) => _checkInternet(),
    );
    print("❌ Internet yo‘q — tekshirish taymeri ishga tushdi.");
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

  List<String> parseImages(dynamic images) {
    if (images == null || images.toString().isEmpty || images == "null") {
      return [];
    }
    if (images is List<String>) return images;
    if (images is String) {
      try {
        final decoded = jsonDecode(images);
        if (decoded is List) {
          return decoded.whereType<String>().toList();
        }
      } catch (e) {
        print("❌ Image decoding xatosi: $e");
      }
    }
    return [];
  }

  Future<List<String>> encodeImagesToBase64(List<String> imagePaths) async {
    List<String> base64Images = [];
    for (String path in imagePaths) {
      final file = File(path);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        base64Images.add(base64Encode(bytes));
      }
    }
    return base64Images;
  }

  Future<void> _sendForms(BuildContext context) async {
    if (_isSending) {
      print("⏳ Yuborish hali davom etmoqda — yangi yuborish bekor qilindi.");
      return;
    }

    _isSending = true;

    try {
      final forms = await DatabaseHelperThree.instance.fetchFormsOffline();

      if (forms.isEmpty) {
        print("✅ Barcha formalar yuborilgan.");
        _sendTimer?.cancel();
        return;
      }

      for (var form in forms) {
        final base64Images = await encodeImagesToBase64(
          parseImages(form.images),
        );
        final apiHelper = ApiHelper();

        if (base64Images.isNotEmpty) {
          try {
            final response = await apiHelper
                .post('/agents/client/store_all/${form.id}', {
                  'comment': form.commentary,
                  'time': form.eventDate,
                  'created_at': form.submittedAt,
                  'latitude': form.latitude,
                  'longitude': form.longitude.toString(),
                  'files': base64Images,
                  'phone_number': form.phone,
                  'phone_name': form.user_name,
                  'status': form.name,
                });

            if (response.statusCode >= 200 && response.statusCode < 300) {
              // ✅ Yuborish muvaffaqiyatli
              print('📤 Forma ${form.id} muvaffaqiyatli yuborildi.');
              showLocalNotification(
                title: "Diqqat!",
                body: "✅ Obxod ${form.id} serverga yuborildi.",
              );
              await DatabaseHelperThree.instance.deleteForm(form.id!);
              print("🗑️ Forma ${form.id} bazadan o‘chirildi.");
            } else {
              print("hello:Api hatoloik");
              form.isfailed = 1;
              await DatabaseHelperThree.instance.updateForm(form);
              print(
                "❌ Forma ${form.id} yuborishda xatolik: ${response.statusCode}",
              );
              showLocalNotification(
                title: "Diqqat!",
                body:
                    "❗ Obxod ${form.id} yuborishda xatolik: ${response.statusCode}",
              );
            }
          } catch (e) {
            print("hello:Api hatolik yo'q");
            form.isfailed = 1;
            await DatabaseHelperThree.instance.updateForm(form);
            print("❌ Forma ${form.id} yuborishda Exception: $e");
            showLocalNotification(
              title: "Xatolik!",
              body: "❗ Obxod ${form.id} yuborishda xatolik: $e",
            );
            _sendTimer?.cancel();
          }
        } else {
          ErrorMessage.show(
            context,
            "❗ Ma'lumotlardan biri yo‘q yoki noto‘g‘ri.",
          );
        }
      }
    } catch (e) {
      print("❌ Yuborishda xatolik: $e");
      showLocalNotification(
        title: "Xatolik!",
        body: "❗ Obxodni yuborishda xatolik: ${e.toString()}",
      );
      _sendTimer?.cancel();
    } finally {
      _isSending = false;
    }
  }

  Future<bool> _hasPendingForms() async {
    final forms = await DatabaseHelperThree.instance.fetchFormsOffline();
    return forms.isNotEmpty;
  }

  void stop() {
    _sendTimer?.cancel();
    _checkTimer?.cancel();
    internetSubscription?.cancel();
    print("⛔ SyncServiceThree to‘xtatildi.");
  }
}
