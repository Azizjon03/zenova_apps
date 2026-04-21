import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:legal_mobile/services/environment_manager.dart';

class ApiHelper {
  // static const String baseUrl = 'http://192.168.7.88:8000/api';
   static const String baseUrl = 'https://api.trackcoll.uz/api';
  static const String baseUrlTest = 'https://apitest.trackcoll.uz/api';
  static const String dataBaseUrl = 'https://s3.trackcoll.uz';
  static const String fileUrl = 'https://api.trackcoll.uz';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final EnvironmentManager _envManager = EnvironmentManager();

  /// Get the current base URL based on environment mode
  String get currentBaseUrl {
    return _envManager.isTestMode ? baseUrlTest : baseUrl;
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  /// GET so'rov
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final token = await getToken();
    final uri = Uri.parse(
      '$currentBaseUrl$endpoint',
    ).replace(queryParameters: queryParameters);
    final response = await http
        .get(uri, headers: _headers(token))
        .timeout(timeout);
    _handleErrors(response);
    return response;
  }

  /// POST so'rov
  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? customHeaders,
    bool skipErrorHandling = false,
  }) async {
    final token = await getToken();
    final url = Uri.parse('$currentBaseUrl$endpoint');

    print('=== API POST DEBUG ===');
    print('URL: $url');
    print('Environment: ${_envManager.isTestMode ? "TEST" : "PRODUCTION"}');
    print('Request body: ${json.encode(body)}');

    final headers = _headers(token);
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(body),
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (!skipErrorHandling) {
      _handleErrors(response);
    }

    return response;
  }

  /// Multipart PATCH so'rov
  Future<http.Response> patch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$currentBaseUrl$endpoint');
    final response = await http.patch(
      url,
      headers: _headers(token),
      body: json.encode(body),
    );

    _handleErrors(response);
    return response;
  }

  Future<http.Response> postJson(
    String endpoint,
    Map<String, dynamic> fields,
    List<String> base64Images,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$currentBaseUrl$endpoint');

    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final body = jsonEncode({...fields, 'files': base64Images});

    try {
      final response = await http.post(url, headers: headers, body: body);

      return response;
    } catch (e) {
      throw Exception("Xatolik: $e");
    }
  }

  /// Multipart POST so'rov (fayl yuklash uchun)
  Future<http.Response> postMultipart(
    String endpoint, {
    required String filePath,
    required String fileFieldName,
    Map<String, String>? additionalFields,
  }) async {
    final token = await getToken();
    final url = Uri.parse('$currentBaseUrl$endpoint');

    final request = http.MultipartRequest('POST', url);

    // Add authorization header
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    // Add file
    request.files.add(
      await http.MultipartFile.fromPath(fileFieldName, filePath),
    );

    // Add additional fields
    if (additionalFields != null) {
      request.fields.addAll(additionalFields);
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      _handleErrors(response);
      return response;
    } catch (e) {
      throw Exception("Multipart upload xatolik: $e");
    }
  }

  /// So'rov uchun umumiy headerlar
  Map<String, String> _headers(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Xatoliklarni qayta ishlash
  void _handleErrors(http.Response response) {
    if (response.statusCode >= 400) {
      throw Exception(
        'Error: ${response.statusCode}, Message: ${response.body}',
      );
    }
  }
}
