import 'dart:convert'; // API uchun
import 'package:legal_mobile/helper/api_helper.dart';

import '../helper/db_helper.dart';

class DistrictService {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;
  final ApiHelper apiHelper = ApiHelper();
  Future<List<Map<String, dynamic>>> fetchDistricts() async {
    // 1. Mahalliy ma'lumotlar bazasidan districts ma'lumotlarini olish
    final localData = await dbHelper.fetchDistricts();
    if (localData.isNotEmpty) {
      // Mahalliy ma'lumotlar mavjud bo'lsa, qaytaradi
      return localData;
    }

    // 2. Agar ma'lumot bo'lmasa, API'dan districts ma'lumotlarini olish
    final apiData = await _fetchDistrictsFromAPI();

    // 3. API'dan olingan ma'lumotlarni mahalliy bazaga saqlash
    for (final district in apiData) {
      await dbHelper.insertDistrict(district);
    }

    // API'dan olingan ma'lumotni qaytaradi
    return apiData;
  }

  Future<List<Map<String, dynamic>>> _fetchDistrictsFromAPI() async {
    final response = await apiHelper.get('/reference/districts');
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((district) => district as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to load districts');
    }
  }

  Future<List<Map<String, dynamic>>> fetchRegions() async {
    final response = await apiHelper.get('/agents/list_district');
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((district) => district as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to load districts');
    }
  }
}
