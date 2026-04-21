import 'dart:convert';

import '../../../helper/api_helper.dart';
import '../model/check_record_model.dart';

class SentChecksRepository {
  static const String endpoint = "/agents/client/payment_check/list";

  Future<List<CheckRecordModel>> fetchSentChecks({
    required int page,
    int? agentId,
    String? startDate,
    String? endDate,
    String? contractNumber,
    String? managerStatus,
    int? companyId,
  }) async {
    String queryParams = "?page=$page&per_page=10";

    if (agentId != null) {
      queryParams += "&agent_id=$agentId";
    }

    if (startDate != null && startDate.isNotEmpty) {
      queryParams += "&start_date=$startDate";
    }

    if (endDate != null && endDate.isNotEmpty) {
      queryParams += "&end_date=$endDate";
    }

    if (contractNumber != null && contractNumber.isNotEmpty) {
      queryParams += "&contract_number=$contractNumber";
    }

    if (managerStatus != null && managerStatus.isNotEmpty) {
      queryParams += "&manager_status=$managerStatus";
    }

    if (companyId != null) {
      queryParams += "&company_id=$companyId";
    }

    final response = await ApiHelper().get("$endpoint$queryParams");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // Handle different response formats
      dynamic resultData;
      if (data["result"] != null && data["result"]['data'] != null) {
        resultData = data["result"]['data'];
      } else if (data['data'] != null) {
        resultData = data['data'];
      } else {
        resultData = [];
      }

      if (resultData is List) {
        return resultData.map((e) => CheckRecordModel.fromJson(e)).toList();
      } else {
        throw Exception("Invalid JSON format: $resultData");
      }
    } else {
      throw Exception('API error: ${response.statusCode} - ${response.body}');
    }
  }
}
