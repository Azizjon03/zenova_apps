import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service to manage environment switching between production and test modes
class EnvironmentManager {
  static final EnvironmentManager _instance = EnvironmentManager._internal();
  factory EnvironmentManager() => _instance;
  EnvironmentManager._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _envKey = 'app_environment_mode';

  bool _isTestMode = false;

  /// Initialize and load the saved environment mode
  Future<void> initialize() async {
    final savedMode = await _storage.read(key: _envKey);
    _isTestMode = savedMode == 'test';
  }

  /// Check if app is in test mode
  bool get isTestMode => _isTestMode;

  /// Switch to test mode
  Future<void> enableTestMode() async {
    _isTestMode = true;
    await _storage.write(key: _envKey, value: 'test');
  }

  /// Switch to production mode
  Future<void> enableProductionMode() async {
    _isTestMode = false;
    await _storage.write(key: _envKey, value: 'production');
  }

  /// Toggle between test and production modes
  Future<void> toggleMode() async {
    if (_isTestMode) {
      await enableProductionMode();
    } else {
      await enableTestMode();
    }
  }

  /// Get the current mode name
  String get currentMode => _isTestMode ? 'Test' : 'Production';
}
