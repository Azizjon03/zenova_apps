import 'dart:convert';
import 'dart:io';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Android system services
import 'package:intl/intl.dart';
import 'package:legal_mobile/screens/by_pass/by_pass.dart' hide AppColors;
import 'package:legal_mobile/screens/home_page/dashboard_page/widget/shimmer_widget.dart';
import 'package:legal_mobile/screens/notification/notification_page.dart';
import 'package:legal_mobile/screens/region_screen.dart';
import 'package:legal_mobile/screens/search_screen.dart';
import 'package:legal_mobile/screens/tasks_screen.dart';
import 'package:location/location.dart' as loc;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart' as perm;
import 'package:url_launcher/url_launcher.dart';
import '../../../helper/api_helper.dart';
import '../../../helper/colors.dart';
import '../../../helper/db_helper.dart';
import '../../../helper/router/app_router.dart';
import '../../../services/locationGetInfo.dart';
import '../../../services/storage_service.dart';
import '../../contract_list_by_company.dart';
import '../../profile/profile_page.dart';
import '../../obhod_tasks_page.dart';
import '../../sent_checks/page/sent_checks_page.dart';
import '../weekly_contracts/weekly_contracts_page.dart';
import 'package:badges/badges.dart' as badges;

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainPage> with WidgetsBindingObserver {
  String address = "loading".tr();
  Map<String, dynamic> portfolioData = {};
  Map<String, dynamic> byPassDetails = {};
  Map<String, dynamic> checkStatistics = {};
  Map<String, dynamic> weeklyStatistics = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  late String _name = "Имя пользователя";
  LocationService locationService = LocationService();
  int _unsentFormsCount = 0;
  int _unsentAudiosCount = 0;
  int _unsentChecksCount = 0;

  // Cache timestamps to prevent excessive API calls
  DateTime? _lastPortfolioFetch;
  DateTime? _lastByPassFetch;
  DateTime? _lastCheckStatisticsFetch;
  DateTime? _lastWeeklyStatisticsFetch;
  static const _cacheValidityDuration = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Android specific initialization optimizations
    _enableAndroidOptimizations();

    // Initialize data in background to prevent UI blocking
    _initializeDataSafely();
  }

  // Enable Android specific performance optimizations
  void _enableAndroidOptimizations() {
    // Enable hardware acceleration for better scrolling
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: [SystemUiOverlay.top],
    );

    // Android specific memory optimization
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
    );
  }

  // Safe initialization with proper error handling
  Future<void> _initializeDataSafely() async {
    if (!mounted) return;

    try {
      setState(() => _isLoading = true);

      // 0. Vaqt tekshirish
      await _checkDeviceTime();

      // 1. Form countni birinchi chaqirish
      await _refreshFormCount();

      // Android specific memory optimization
      try {
        final freeMemory = await _checkFreeMemory();
        if (freeMemory < 100) {
          // Less than 100MB free
          print('Low memory detected: ${freeMemory}MB free');
          // Use minimal initialization for low memory devices
          await _minimalInitialization();
          return;
        }
      } catch (e) {
        print('Memory check error: $e');
        // Continue with normal initialization if memory check fails
      }

      // Load critical data in parallel for better performance
      await Future.wait([_getUserInfo(), getByPass()], eagerError: true);

      // Load other data in background without blocking UI
      _loadBackgroundData();
    } catch (e) {
      print('Critical initialization error: $e');
      if (mounted) {
        _showError('Initialization failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Add refresh functionality
  Future<void> _refreshData() async {
    if (!mounted || _isRefreshing) return;

    setState(() => _isRefreshing = true);

    try {
      // Force refresh all data
      await Future.wait([
        _getUserInfo(),
        getByPass(forceRefresh: true),
        _fetchPortfolioDataSafely(forceRefresh: true),
        getCheckStatistics(forceRefresh: true),
        getWeeklyStatistics(forceRefresh: true),
      ]);

      await _refreshFormCount();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('data_refreshed_successfully'.tr()),
            duration: const Duration(seconds: 1),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Refresh error: $e');
      if (mounted) {
        _showError('refresh_failed'.tr());
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  // Check device time against server time
  Future<void> _checkDeviceTime() async {
    try {
      final api = ApiHelper();
      final response = await api.get('/reference/times/get_current_time');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final serverTimeStr = data['result']['now'];

        // Parse server time
        final serverTime = DateTime.parse(serverTimeStr);
        final deviceTime = DateTime.now();

        // Calculate difference in minutes
        final difference = deviceTime.difference(serverTime).inMinutes.abs();

        // If difference is more than 5 minutes, show warning
        if (difference > 5 && mounted) {
          _showTimeWarningDialog();
        }
      }
    } catch (e) {
      debugPrint('Error checking device time: $e');
    }
  }

  void _showTimeWarningDialog() {
    showDialog(
      context: context,
      // prevent tapping outside to dismiss
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        // prevent back button from dismissing the dialog
        onWillPop: () async => false,
        child: AlertDialog(
          title: Row(
            children: [
              Icon(Icons.access_time, color: Colors.orange, size: 28),
              SizedBox(width: 8),
              Text('attention'.tr()),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('time_sync_warning'.tr(), style: TextStyle(fontSize: 16)),
              SizedBox(height: 12),
              Text(
                'time_sync_instruction'.tr(),
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () async {
                // Do NOT close the dialog here so user cannot dismiss it by the button.
                // Open system settings to allow user to change device time.
                await perm.openAppSettings();
              },
              icon: Icon(Icons.settings),
              label: Text('settings'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5E4DB2),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> getByPass({bool forceRefresh = false}) async {
    // Check cache validity
    if (!forceRefresh &&
        _lastByPassFetch != null &&
        DateTime.now().difference(_lastByPassFetch!) < _cacheValidityDuration &&
        byPassDetails.isNotEmpty) {
      print('Using cached bypass data');
      return;
    }

    try {
      final api = ApiHelper();
      final response = await api.get('/agents/get_by_pass_statistics');
      if (response.statusCode == 200) {
        // Handle successful response
        final data = json.decode(response.body);
        print('Bypass statistics fetched: ${data['result']}');
        if (mounted) {
          setState(() {
            byPassDetails = data['result'];
            _lastByPassFetch = DateTime.now();
          });
        }
      } else {
        // Handle error response
        debugPrint('Failed to fetch bypass statistics: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching bypass statistics: $e');
    }
  }

  Future<void> getWeeklyStatistics({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _lastWeeklyStatisticsFetch != null &&
        DateTime.now().difference(_lastWeeklyStatisticsFetch!) <
            _cacheValidityDuration &&
        weeklyStatistics.isNotEmpty) {
      return;
    }

    try {
      final api = ApiHelper();
      final response = await api.get(
        '/collections/hard/weekly-assignments/my-statistics',
      );
      print('=== WEEKLY STATISTICS RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('==================================');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = data['result'] ?? data['data'];
        if (result is Map && mounted) {
          setState(() {
            weeklyStatistics = Map<String, dynamic>.from(result);
            _lastWeeklyStatisticsFetch = DateTime.now();
          });
        }
      } else {
        debugPrint(
          'Failed to fetch weekly statistics: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching weekly statistics: $e');
    }
  }

  Future<void> getCheckStatistics({bool forceRefresh = false}) async {
    // Check cache validity
    if (!forceRefresh &&
        _lastCheckStatisticsFetch != null &&
        DateTime.now().difference(_lastCheckStatisticsFetch!) <
            _cacheValidityDuration &&
        checkStatistics.isNotEmpty) {
      print('Using cached check statistics data');
      return;
    }

    try {
      final api = ApiHelper();
      final response = await api.get(
        '/agents/client/payment_check/get_check_statistics',
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Check statistics fetched: ${data['result']}');
        if (mounted) {
          setState(() {
            checkStatistics = data['result'];
            _lastCheckStatisticsFetch = DateTime.now();
          });
        }
      } else {
        debugPrint('Failed to fetch check statistics: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching check statistics: $e');
    }
  }

  // Check available memory - Android specific implementation
  Future<double> _checkFreeMemory() async {
    try {
      // Android specific memory check using /proc/meminfo
      final process = await Process.run('cat', ['/proc/meminfo']);
      if (process.exitCode == 0) {
        final memInfo = process.stdout.toString();
        final memAvailable = RegExp(
          r'MemAvailable:\s+(\d+)\s+kB',
        ).firstMatch(memInfo);
        if (memAvailable != null) {
          final availableKB = int.parse(memAvailable.group(1)!);
          return availableKB / 1024; // Convert to MB
        }

        // Fallback method for Android
        final memFree = RegExp(r'MemFree:\s+(\d+)\s+kB').firstMatch(memInfo);
        if (memFree != null) {
          final freeKB = int.parse(memFree.group(1)!);
          return freeKB / 1024; // Convert to MB
        }
      }

      return 500; // Safe default for Android
    } catch (e) {
      print('Android memory check failed: $e');
      return 500; // Safe default
    }
  }

  // Minimal initialization for low memory devices
  Future<void> _minimalInitialization() async {
    try {
      // Only load critical user info
      await _getUserInfo();

      // Show low memory warning
      if (mounted) {
        _showError('Low memory detected. Some features are limited.');
      }
    } catch (e) {
      print('Minimal initialization error: $e');
    }
  }

  // Load non-critical data in background
  void _loadBackgroundData() {
    // Use Future.microtask to avoid blocking UI thread
    Future.microtask(() async {
      try {
        // Only proceed if widget is still mounted
        if (!mounted) return;

        await Future.wait([
          _fetchLocationSafely(),
          _fetchPortfolioDataSafely(),
          _fetchResultSafely(),
          getCheckStatistics(),
          getWeeklyStatistics(),
        ]);
      } catch (e) {
        print('Background data loading error: $e');
        if (mounted) {
          _showError('Some data could not be loaded');
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Handle app lifecycle to prevent memory issues
    switch (state) {
      case AppLifecycleState.paused:
        // App is going to background
        break;
      case AppLifecycleState.resumed:
        // App came back to foreground - refresh data if needed
        if (mounted) {
          _loadBackgroundData();
        }
        break;
      case AppLifecycleState.detached:
        // App is being terminated
        break;
      default:
        break;
    }
  }

  Future<void> fetchResult() async {
    final api = ApiHelper();
    final response = await api.get('/calls/tasks/types?origin=hard');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      final results = jsonData['result'];
      await DatabaseStatusHelper.instance.insertTaskTranslationsFromApi(
        results,
      );
    } else {
      throw Exception('Failed to load client');
    }
  }

  // Safe wrapper methods with timeout and error handling
  Future<void> _fetchLocationSafely() async {
    try {
      await _fetchLocation().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('Location fetch timeout');
          if (mounted) {
            setState(() => address = "Location timeout");
          }
        },
      );
    } catch (e) {
      print('Location fetch error: $e');
      if (mounted) {
        setState(() => address = "Location unavailable");
      }
    }
  }

  Future<void> _fetchPortfolioDataSafely({bool forceRefresh = false}) async {
    try {
      await _fetchPortfolioData(forceRefresh: forceRefresh).timeout(
        const Duration(seconds: 15),
        onTimeout: () => print('Portfolio data fetch timeout'),
      );
    } catch (e) {
      print('Portfolio data fetch error: $e');
    }
  }

  Future<void> _fetchResultSafely() async {
    try {
      await fetchResult().timeout(
        const Duration(seconds: 15),
        onTimeout: () => print('Result fetch timeout'),
      );
    } catch (e) {
      print('Result fetch error: $e');
    }
  }

  Future<void> _fetchLocation({int retryCount = 0}) async {
    final loc.Location location = loc.Location();
    const int maxRetries = 3;
    try {
      if (!await location.serviceEnabled() &&
          !await location.requestService()) {
        print("Location xizmati o'chirilgan.");
        return;
      }
      final loc.PermissionStatus permissionStatus = await location
          .hasPermission();
      if (permissionStatus == loc.PermissionStatus.denied) {
        final loc.PermissionStatus requestedPermission = await location
            .requestPermission();
        if (requestedPermission != loc.PermissionStatus.granted) {
          _showPermissionDialog();
          return;
        }
      } else if (permissionStatus == loc.PermissionStatus.deniedForever) {
        _showPermissionDialog();
        return;
      }

      // Location olish
      await _getLocationAndSetAddress(location);
    } catch (e) {
      print('Location olishda xatolik: $e');

      if (retryCount < maxRetries) {
        print("Qayta urinish... (${retryCount + 1})");

        // 5 soniyadan keyin qayta urinish (40 soniya emas)
        await Future.delayed(const Duration(seconds: 5));
        await _fetchLocation(retryCount: retryCount + 1);
      } else {
        print("Max urinishlar soniga yetdi.");
        if (mounted) {
          setState(() => address = "Location unavailable");
        }
      }
    }
  }

  Future<void> _getLocationAndSetAddress(loc.Location location) async {
    try {
      final loc.LocationData locationData = await location.getLocation();

      final fetchedAddress = await locationService.getAddressFromCoordinates(
        locationData.latitude!,
        locationData.longitude!,
      );

      setState(() => address = fetchedAddress);
    } catch (e) {
      print('Manzil olishda xatolik: $e');
      rethrow;
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Location ruxsatini berish'),
          content: const Text(
            'Ilova location ma\'lumotlarini olish uchun ruxsat talab qiladi. '
            'Sozlamalarga o‘tib, ruxsat bering.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await perm.openAppSettings();

                if (await perm.Permission.locationWhenInUse.status.isGranted ||
                    await perm.Permission.locationAlways.status.isGranted) {
                  _fetchLocation(); // Ruxsat berilgan bo‘lsa, location olishni davom ettiramiz
                } else {
                  print('Foydalanuvchi ruxsat bermadi');
                }
              },
              child: const Text('Sozlamalarga o‘tish'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchPortfolioData({bool forceRefresh = false}) async {
    // Check cache validity
    if (!forceRefresh &&
        _lastPortfolioFetch != null &&
        DateTime.now().difference(_lastPortfolioFetch!) <
            _cacheValidityDuration &&
        portfolioData.isNotEmpty) {
      print('Using cached portfolio data');
      return;
    }

    try {
      final api = ApiHelper();
      final response = await api.get('/agents/current_amount');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            portfolioData = data;
            _lastPortfolioFetch = DateTime.now();
          });
        }
      }
    } catch (e) {
      print('Error fetching portfolio data: $e');
    }
  }

  String _formatCurrency(dynamic amount) {
    try {
      if (amount == null) return '0';

      // Handle different types safely
      final double parsedAmount;
      if (amount is String) {
        if (amount.isEmpty) return '0';
        parsedAmount = double.tryParse(amount) ?? 0.0;
      } else if (amount is num) {
        parsedAmount = amount.toDouble();
      } else {
        return '0';
      }

      // Format with proper number formatting
      final formatter = NumberFormat('#,##0', 'en_US');
      return formatter.format(parsedAmount).replaceAll(',', ' ');
    } catch (e) {
      print('Currency formatting error: $e');
      return '0';
    }
  }

  void getToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    final api = ApiHelper();
    if (token != null) {
      print("FCM Token: $token");
      final firebaseToken = await api.patch('/firebase/update_fcm_token', {
        "fcm_token": token,
      });
      if (firebaseToken.statusCode == 200) {
        print('Firebase token updated');
      } else {
        print('Error updating firebase token: ${firebaseToken.statusCode}');
      }
    } else {
      print("FCM Token mavjud emas.");
    }
  }

  void showLoggedOutDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("attention".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("account_block".tr()),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              // Clear storage and logout
              final store = StorageService();
              await store.deleteUser();
              await store.deleteToken();

              // Navigate to login page using AutoRoute
              if (context.mounted) {
                print('work');
                context.router.navigate(const LoginRoute());
              }
            },
            child: Text("logout".tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _getUserInfo() async {
    final store = StorageService();
    final api = ApiHelper();
    final String dataBaseUrl = ApiHelper.dataBaseUrl;

    try {
      // Add timeout to prevent hanging
      final response = await api
          .get(
            "/users/me",
            queryParameters: {
              'unsent_bypass': _unsentFormsCount.toString(),
              'unsent_audios': _unsentAudiosCount.toString(),
              'unsent_checks': _unsentChecksCount.toString(),
            },
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('User info request timeout');
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = data['result'];
        print('User info retrieved successfully: $result');

        // Save user data
        await store.saveUser(result);

        // Update FCM token if needed (non-blocking)
        if (result['fcm_token'] == null) {
          Future.microtask(() => getToken());
        }

        _updateUserInfo(result);

        // Check app version (non-blocking)
        final latestAppVersion = result['latest_app_version'];
        final baseUrl = "$dataBaseUrl/storage/public/app/";
        Future.microtask(
          () => checkAppVersion(
            context,
            latestVersion: latestAppVersion['version'],
            updateUrl: baseUrl + latestAppVersion['url'],
          ),
        );
      } else {
        throw Exception("Unexpected status code: ${response.statusCode}");
      }
    } catch (e, stackTrace) {
      print('Error fetching user info: $e');
      print(stackTrace);

      if (mounted) {
        if (e.toString().contains('400')) {
          final errorStr = e.toString();
          String message = '';

          final jsonStart = errorStr.indexOf('{');
          if (jsonStart != -1) {
            final jsonPart = errorStr.substring(jsonStart);
            final data = jsonDecode(jsonPart);
            final errors = data['errors'];
            if (errors is List && errors.isNotEmpty) {
              message = errors[0]['message'] ?? '';
            }
          }
          showLoggedOutDialog(context, message);
        } else {
          // Show internet connection error for other errors
          _showError('no_internet_connection'.tr());
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _updateUserInfo(Map<String, dynamic> user) {
    setState(() {
      _name = user['name'] ?? "Имя пользователя";
    });
  }

  void _showError(String message) {
    try {
      if (!mounted) return;

      // Android optimized error display (including Honor X9C)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
          backgroundColor: Colors.red[700], // Android specific styling
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      print('Error showing message: $e');
      print('Error showing message: $e');
    }
  }

  bool isVersionLower(String currentVersion, String latestVersion) {
    List<String> currentParts = currentVersion.split('.');
    List<String> latestParts = latestVersion.split('.');

    for (int i = 0; i < currentParts.length && i < latestParts.length; i++) {
      int currentPart = int.parse(currentParts[i]);
      int latestPart = int.parse(latestParts[i]);
      // Versiyalarni solishtiramiz

      if (currentPart < latestPart) {
        return true;
      } else if (currentPart > latestPart) {
        return false;
      }
    }

    // Agar barcha qismlar teng bo‘lsa, versiyalar teng
    // Agar latestVersion uzunroq bo‘lsa, u yangiroq deb hisoblash mumkin
    return latestParts.length > currentParts.length;
  }

  bool isForceUpdateNeeded(String currentVersion, String latestVersion) {
    List<int> currentParts = currentVersion.split('.').map(int.parse).toList();
    List<int> latestParts = latestVersion.split('.').map(int.parse).toList();

    for (int i = 0; i < 3; i++) {
      if (latestParts[i] > currentParts[i]) {
        return true;
      } else if (latestParts[i] < currentParts[i]) {
        return false;
      }
    }

    return false;
  }

  Future<void> checkAppVersion(
    BuildContext context, {
    required String latestVersion,
    required String updateUrl,
  }) async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentVersion = packageInfo.version;
    bool forceUpdate = isForceUpdateNeeded(currentVersion, latestVersion);
    if (isVersionLower(currentVersion, latestVersion)) {
      if (forceUpdate) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              title: Text('update'.tr()),
              content: Text('update_message'.tr()),
              actions: [
                TextButton(
                  child: Text('download'.tr()),
                  onPressed: () async {
                    final Uri uri = Uri.parse(updateUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      } else {
        showDialog(
          context: context,
          barrierDismissible: true,
          builder: (context) {
            return AlertDialog(
              title: Text('update'.tr()),
              content: Text('update_message'.tr()),
              actions: [
                TextButton(
                  child: Text('download'.tr()),
                  onPressed: () async {
                    final Uri uri = Uri.parse(updateUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                ),
                TextButton(
                  child: Text('next'.tr()),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: _buildAppBar(),
        body: _isLoading ? DashboardShimmer() : _buildContent(),
        // Honor X9C specific: Enable hardware acceleration
        resizeToAvoidBottomInset: false,
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFF5E4DB2),
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          // Android optimized scrolling physics
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildPortfolioHeader(),
              _buildByPassStatistics(),
              _buildCheckStatistics(),
              _buildCompanySummary(),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF5E4DB2),
      elevation: 0,
      toolbarHeight: 56.0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );

              if (result == true) {
                setState(() {
                  DatabaseHelperThree.instance.fetchAllForms();
                });
                _refreshFormCount();
              } else {
                setState(() {
                  DatabaseHelperThree.instance.fetchAllForms();
                });
              }
              _refreshFormCount();
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF6B5BB8),
                  foregroundColor: Colors.white,
                  child: Text(_getInitials(_name)),
                ),
              ],
            ),
          ),
          _buildLocationBadge(),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationListPage()),
              );
            },
            child: const Icon(
              Icons.notifications,
              color: Colors.white,
              size: 28,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchScreen()),
              ).then((_) {
                _refreshFormCount();
              });
            },
            child: const Icon(Icons.search, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshFormCount() async {
    try {
      final formsCount = await DatabaseHelperThree.instance.getFormCount();
      final audios = await DatabaseHelperFour.instance.getUnuploadedAudios();
      final checks = await DatabaseHelperCheckFiles.instance
          .fetchUnsyncedCheckFiles();

      if (mounted) {
        setState(() {
          _unsentFormsCount = formsCount;
          _unsentAudiosCount = audios.length;
          _unsentChecksCount = checks.length;
        });
      }
    } catch (e) {
      debugPrint('Error refreshing form count: $e');
    }
  }

  String _getInitials(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return '';
    final names = fullName.trim().split(' ').where((n) => n.isNotEmpty).toList();
    if (names.isEmpty) return '';
    return names.length > 1
        ? '${names[0][0]}${names[1][0]}'.toUpperCase()
        : names[0][0].toUpperCase();
  }

  Widget _buildLocationBadge() {
    return GestureDetector(
      onTap: () {
        print(address);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF6B5BB8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF6B5BB8), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Show loading indicator when address is loading
            if (address == "Загрузка..." ||
                address == "Location timeout" ||
                address == "Location unavailable")
              const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            // Location icon for loaded addresses
            if (address != "Загрузка..." &&
                address != "Location timeout" &&
                address != "Location unavailable")
              const Padding(
                padding: EdgeInsets.only(right: 6.0),
                child: Icon(Icons.location_on, size: 16, color: Colors.white),
              ),
            Flexible(
              child: Text(
                address,
                style: TextStyle(color: AppColors.textColor, fontSize: 14),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(16.0),
        bottomRight: Radius.circular(16.0),
      ),
      child: Container(
        height: 300.0,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/back.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'portfel'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              AnimatedSwitcher(
                duration: const Duration(seconds: 1),
                child: Text(
                  "${_formatCurrency(portfolioData['all_amount'])} UZS",
                  key: ValueKey(portfolioData['all_amount']),
                  style: const TextStyle(color: Colors.white, fontSize: 24.0),
                ),
              ),
              const SizedBox(height: 0.1),
              AnimatedSwitcher(
                duration: const Duration(seconds: 1),
                child: Text(
                  "${portfolioData['all_clients']} ${'contracts'.tr()}",
                  key: ValueKey(portfolioData['all_clients']),
                  style: const TextStyle(color: Colors.white, fontSize: 16.0),
                ),
              ),
              _buildPortfolioActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildByPassStatistics() {
    if (byPassDetails.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ByPassPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 16),
              child: Text(
                'statistic_bypass'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColorBlack,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    title: 'accepted'.tr(),
                    count: byPassDetails['accepted']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                  _buildStatItem(
                    title: 'pending'.tr(),
                    count: byPassDetails['pending']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                  _buildStatItem(
                    title: 'rejected'.tr(),
                    count: byPassDetails['rejected']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckStatistics() {
    if (checkStatistics.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SentChecksPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 16),
              child: Text(
                'sent_checks'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColorBlack,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    title: 'accepted'.tr(),
                    count: checkStatistics['accepted']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                  _buildStatItem(
                    title: 'pending'.tr(),
                    count: checkStatistics['pending']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                  _buildStatItem(
                    title: 'rejected'.tr(),
                    count: checkStatistics['rejected']?.toString() ?? '0',
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required String count,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.subTextColor,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          count,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPortfolioActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Expanded(
          child: _buildActionItem(
            icon: 'contract.png',
            label: 'contracts'.tr(),
            onTap: () => _onActionTap('contract'),
          ),
        ),
        Expanded(
          child: _buildActionItem(
            icon: 'uncommit.png',
            label: 'proses_contracts'.tr(),
            onTap: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('in_development'.tr()))),
          ),
        ),
        Expanded(child: _buildWeeklyContractsAction()),
      ],
    );
  }

  Widget _buildActionItem({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/$icon', width: 56, height: 56),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyContractsAction() {
    final total = (weeklyStatistics['total'] as num?)?.toInt() ?? 0;
    final worked = (weeklyStatistics['worked'] as num?)?.toInt() ?? 0;
    final notWorked = (weeklyStatistics['not_worked'] as num?)?.toInt() ?? 0;
    final allDone = total > 0 && notWorked == 0;
    final accent = allDone ? Colors.green : Colors.amber;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WeeklyContractsPage()),
        ).then((_) => getWeeklyStatistics(forceRefresh: true));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withOpacity(0.18),
                  border: Border.all(color: accent, width: 2),
                ),
                child: Icon(
                  allDone ? Icons.check_circle : Icons.event_note,
                  color: accent,
                  size: 28,
                ),
              ),
              if (total > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: allDone ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    constraints: const BoxConstraints(minWidth: 22),
                    child: Text(
                      '$worked/$total',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              'weekly_contracts'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanySummary() {
    if (portfolioData.isEmpty || portfolioData['company_data'] == null) {
      return const SizedBox.shrink();
    }

    final List<Map<String, dynamic>> companies =
        List<Map<String, dynamic>>.from(portfolioData['company_data']);

    return Container(
      margin: const EdgeInsets.all(16),
      // padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              'portfolio_by_organizations'.tr(),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textColorBlack,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Column(
            children: companies.map((company) {
              final String name = company['name'];
              final String amount = company['amount'].toString();
              final String acceptedAmount = company['accepted_amount']
                  .toString();
              final String clients = company['client'].toString();
              final String acceptedClients = company['accepted_client']
                  .toString();
              final double progress =
                  (double.tryParse(acceptedAmount) ?? 0) > 0 &&
                      (double.tryParse(amount) ?? 0) > 0
                  ? (double.parse(acceptedAmount) / double.parse(amount)).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0;
              return Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ContractScreen(company: company),
                        ),
                      );
                      print("id:$company");
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black12, width: 1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textColorBlack,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildProgressBar(progress: progress),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_formatCurrency(amount)} UZS',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorBlack,
                                    ),
                                  ),
                                  Text(
                                    '$clients ${'client'.tr()}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'and'.tr(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.subTextColor,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${_formatCurrency(acceptedAmount)} UZS',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorBlack,
                                    ),
                                  ),
                                  Text(
                                    '$acceptedClients ${'client'.tr()}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar({required double progress}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(5), // Set the border radius to 5
          child: SizedBox(
            height: 8, // Set the desired height
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.subColor,
              color: AppColors.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  String safeCastToString(dynamic value) {
    return value?.toString() ?? '';
  }

  void _onActionTap(String action) {
    if (action == 'contract') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RegionPage()),
      );
    } else if (action == 'task') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => TasksScreen()),
      );
    }
  }
}
