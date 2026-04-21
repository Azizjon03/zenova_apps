import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http_parser/http_parser.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/helper/db_helper.dart';
import 'package:legal_mobile/services/environment_manager.dart';
import 'package:mime/mime.dart';

/// Service for manual audio upload
class AudioUploadService {
  static final AudioUploadService _instance = AudioUploadService._internal();
  factory AudioUploadService() => _instance;
  AudioUploadService._internal();

  final _dio = Dio();
  final _storage = const FlutterSecureStorage();
  final _envManager = EnvironmentManager();

  /// Get the current base URL based on environment mode
  String get currentBaseUrl {
    return _envManager.isTestMode ? ApiHelper.baseUrlTest : ApiHelper.baseUrl;
  }

  /// Manual upload with auto-delete on success
  Future<bool> uploadAudio(File file, {int? clientId}) async {
    try {
      // Check if file exists
      if (!await file.exists()) {
        debugPrint('❌ Audio file not found: ${file.path}');
        return false;
      }

      final stat = file.statSync();
      final fileName = file.path.split(Platform.pathSeparator).last;

      // ❌ NOTO'G'RI:
      // final nameParts = fileName.replaceAll('.mp3', '').split('_');

      // ✅ TO'G'RI - barcha audio formatlar uchun:
      final nameWithoutExt = fileName.replaceAll(
        RegExp(r'\.(mp3|wav|ogg|m4a|aac|flac)$'),
        '',
      );
      final nameParts = nameWithoutExt.split('_');

      final clientName = nameParts.isNotEmpty ? nameParts[0] : 'Unknown';
      final parsedClientId = nameParts.length > 1 ? int.tryParse(nameParts[1]) : null;

      // Use provided clientId or parse from filename
      final finalClientId = clientId ?? parsedClientId;

      if (finalClientId == null) {
        debugPrint('❌ Cannot parse client ID from filename: $fileName');
        return false;
      }

      // Format date as "YYYY-MM-DD HH:MM:SS"
      final audioDate =
          '${stat.modified.year}-'
          '${stat.modified.month.toString().padLeft(2, '0')}-'
          '${stat.modified.day.toString().padLeft(2, '0')} '
          '${stat.modified.hour.toString().padLeft(2, '0')}:'
          '${stat.modified.minute.toString().padLeft(2, '0')}:'
          '${stat.modified.second.toString().padLeft(2, '0')}';

      final token = await _storage.read(key: 'auth_token');

      // Detect MIME type automatically
      final mimeType = lookupMimeType(file.path) ?? 'audio/mpeg';
      final mimeTypeParts = mimeType.split('/');
      final mimeTypeMain = mimeTypeParts.isNotEmpty ? mimeTypeParts[0] : 'audio';
      final mimeTypeSub = mimeTypeParts.length > 1 ? mimeTypeParts[1] : 'mpeg';

      debugPrint('📤 Uploading Audio:');
      debugPrint('  File: $fileName');
      debugPrint('  Size: ${(stat.size / 1024).toStringAsFixed(2)} KB');
      debugPrint('  MIME: $mimeType');
      debugPrint('  Client ID: $finalClientId');
      debugPrint('  Date: $audioDate');

      // Create FormData exactly like cURL
      final formData = FormData.fromMap({
        'audio': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          contentType: MediaType(mimeTypeMain, mimeTypeSub),
        ),
        'audio_date': audioDate,
      });

      final response = await _dio.post(
        '$currentBaseUrl/agents/client/$finalClientId/audio',
        data: formData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          // Debug uchun
          validateStatus: (status) => status! < 500,
        ),
      );

      debugPrint('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Delete file from storage
        await file.delete();

        // Delete record from database
        try {
          final dbHelper = DatabaseHelperFour.instance;
          await dbHelper.deleteAudioByPath(file.path);
          debugPrint('✅ Uploaded, deleted file and database record: $fileName');
        } catch (e) {
          debugPrint('⚠️ File uploaded but failed to delete database record: $e');
        }

        return true;
      } else {
        debugPrint('❌ Upload failed: ${response.statusCode}');
        debugPrint('Response: ${response.data}');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error uploading audio: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }
}
