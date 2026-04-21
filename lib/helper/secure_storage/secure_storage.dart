
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
