import 'dart:convert';

import '../model/special_event.dart';
import 'package:http/http.dart' as http;

class SpecialEventRepository {
  SpecialEventRepository();

  Future<SpecialEventModel> fetchDashboardData(String type) async {
    final uri = Uri.parse('test/api/agents/client/events/agents/$type');
    final response = await http.get(uri, headers: {'Authorization': 'test'});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      return SpecialEventModel.fromJson(data);
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }
}
