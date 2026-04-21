import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }


  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }


  Future<void> saveUser(Map<String, dynamic> value) async {
    String jsonString = jsonEncode(value);
    await _storage.write(key: 'user', value: jsonString);
  }


  Future<Map<String, dynamic>?> getUser() async {
    String? jsonString = await _storage.read(key: 'user');
    if (jsonString == null) return null;
    return jsonDecode(jsonString);
  }
  Future<void> deleteUser() async {
    await _storage.delete(key: 'user');
  }
}

