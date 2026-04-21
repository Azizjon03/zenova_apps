import 'dart:convert';

import '../../../../helper/api_helper.dart';
import '../model/promised_payment_model.dart';

class PromisedPaymentsRepository {
  static const String endpoint = "/agents/client/get_client_debts";

  Future<List<PromisedPaymentModel>> fetchPromisedPayments({
    required int page,
    String? paymentDate,
  }) async {
    String queryParams = "?page=$page&per_page=10";

    if (paymentDate != null && paymentDate.isNotEmpty) {
      queryParams += "&payment_date=$paymentDate";
    }

    final response = await ApiHelper().get("$endpoint$queryParams");

    print("API So'rovi: ${ApiHelper.baseUrl}$endpoint$queryParams");
    print("Status Code: ${response.statusCode}");
    print("Javob: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["result"]['data'] is List) {
        return (data["result"]['data'] as List)
            .map((e) => PromisedPaymentModel.fromJson(e))
            .toList();
      } else {
        throw Exception("Noto'g'ri JSON formati: ${data['data']}");
      }
    } else {
      throw Exception('API xatosi: ${response.statusCode} - ${response.body}');
    }
  }
}
