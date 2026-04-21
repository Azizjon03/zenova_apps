
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:legal_mobile/services/environment_manager.dart';
import 'package:legal_mobile/helper/api_helper.dart';


abstract class Constants {
  /// Get the current base URL based on environment mode
  static String get baseUrl {
    return EnvironmentManager().isTestMode
        ? ApiHelper.baseUrlTest
        : ApiHelper.baseUrl;
  }

  static final NumberFormat formatter = NumberFormat("#,###", "uz_UZ");

  static String formatAmount(dynamic amount) {
    if (amount is num) {
      return formatter.format(amount);
    } else if (amount is String) {
      final parsed = num.tryParse(amount);
      if (parsed != null) {
        return formatter.format(parsed);
      }
    }
    return "0";
  }

}
String formatPhone(String raw) {
  if (raw.length != 9) return raw;

  return '+998 ${raw.substring(0, 2)} ${raw.substring(2, 5)} ${raw.substring(5, 7)} ${raw.substring(7, 9)}';
}



final _storage = FlutterSecureStorage();

Future<void> saveLanguage(String languageCode) async {
  await _storage.write(key: 'selected_language', value: languageCode);
}



Future<String?> getLanguage() async {
  try {
    return await _storage.read(key: 'selected_language');
  } catch (e) {
    print('getLanguage error: $e');
    await deleteLanguage();
    return null;
  }
}


Future<void> deleteLanguage() async {
  await _storage.delete(key: 'selected_language');
}