import 'dart:convert';

String extractErrorMessage(dynamic error) {
  try {
    // Avval exceptionni stringga aylantirib olamiz
    final raw = error.toString();

    // Agar string JSON formatda bo‘lsa, decode qilamiz
    final data = jsonDecode(raw);

    if (data is Map && data['errors'] is List && data['errors'].isNotEmpty) {
      return data['errors'][0]['message'] ?? "Unknown error";
    }
    return "Unknown error";
  } catch (_) {
    // JSON emas bo‘lsa oddiy string qaytariladi
    return error.toString();
  }
}
