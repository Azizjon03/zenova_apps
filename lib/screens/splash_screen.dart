import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../Common/app_asset/app_asset.dart';
import '../helper/router/app_router.dart';
import '../services/storage_service.dart';
import '../services/environment_manager.dart';

@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashPage> {
  final StorageService _storageService = StorageService();
  final EnvironmentManager _envManager = EnvironmentManager();
  Timer? _longPressTimer;
  int _pressStartTime = 0;

  @override
  void initState() {
    print('Building SplashScreen');
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkToken();
    });
  }

  Future<void> _checkToken() async {
    try {
      final token = await _storageService.getToken().timeout(
        const Duration(seconds: 10),
        onTimeout: () => null,
      );

      if (token != null) {
        const Duration(seconds: 3);

        context.router.replace(const HomeRoute());
      } else {
        const Duration(seconds: 3);
        context.router.replace(const LoginRoute());
      }
    } catch (e) {
      const Duration(seconds: 3);
      context.router.replace(const LoginRoute());
    }
  }

  void _onLongPressStart() {
    _pressStartTime = DateTime.now().millisecondsSinceEpoch;
    _longPressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - _pressStartTime;
      if (elapsed >= 3000) {
        _longPressTimer?.cancel();
        _showEnvironmentDialog();
      }
    });
  }

  void _onLongPressEnd() {
    _longPressTimer?.cancel();
    _pressStartTime = 0;
  }

  Future<void> _showEnvironmentDialog() async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Menu'),
        content: Text('Current mode: ${_envManager.currentMode}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _envManager.toggleMode();
              if (!context.mounted) return;
              Navigator.pop(context);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Switched to ${_envManager.currentMode} mode'),
                  backgroundColor: _envManager.isTestMode
                      ? Colors.orange
                      : Colors.green,
                ),
              );
            },
            child: Text(
              _envManager.isTestMode
                  ? 'Switch to Production'
                  : 'Switch to Test',
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onLongPressStart: (_) => _onLongPressStart(),
        onLongPressEnd: (_) => _onLongPressEnd(),
        child: SizedBox.expand(
          child: Image.asset(
            Assets.icon_splash,
            fit: BoxFit.cover, // yoki BoxFit.fill
          ),
        ),
      ),
    );
  }
}
