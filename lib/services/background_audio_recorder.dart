import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' as loc;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'audio_recorder_service.dart';
import 'audio_upload_service.dart';
import '../helper/colors.dart';
import '../helper/db_helper.dart';
import '../screens/audios/audio_list_page.dart';

/// Background audio recorder with confirmation dialog and floating indicator
///
/// Optimized for:
/// - Memory leak prevention with proper disposal
/// - Performance optimization with reduced rebuilds
/// - Robust error handling
/// - Resource cleanup on app termination
class BackgroundAudioRecorder {
  static OverlayEntry? _overlayEntry;
  static final ValueNotifier<bool> isRecordingNotifier = ValueNotifier(false);
  static final ValueNotifier<Duration> recordDurationNotifier = ValueNotifier(
    Duration.zero,
  );

  // Stream subscription tracked for proper disposal
  static StreamSubscription<Duration>? _durationSubscription;
  static String? _currentClientName;
  static int? _currentClientId;

  // Singleton recorder service instance to avoid recreating
  static final AudioRecorderService _recorderService = AudioRecorderService();

  // Track initialization state to prevent duplicate starts
  static bool _isInitialized = false;

  /// Show confirmation dialog and start background recording
  static Future<void> showRecordingConfirmation(
    BuildContext context, {
    required String clientName,
    required int clientId,
  }) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) =>
            _RecordingConfirmationDialog(clientName: clientName),
      );

      if (confirmed == true && context.mounted) {
        await startBackgroundRecording(
          context,
          clientName: clientName,
          clientId: clientId,
        );
      }
    } catch (e) {
      debugPrint('Error showing recording confirmation: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_showing_dialog'.tr()),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Start background recording with floating indicator and foreground service
  static Future<void> startBackgroundRecording(
    BuildContext context, {
    required String clientName,
    required int clientId,
  }) async {
    // Prevent duplicate initialization
    if (_isInitialized) {
      debugPrint('Recording already in progress');
      return;
    }

    try {
      // Start foreground service first
      final serviceStarted = await _startForegroundService(clientName);

      if (!serviceStarted) {
        throw Exception('Failed to start foreground service');
      }

      final success = await _recorderService.startRecording(
        clientName: clientName,
        clientId: clientId,
      );

      if (success) {
        _currentClientName = clientName;
        _currentClientId = clientId;
        isRecordingNotifier.value = true;
        recordDurationNotifier.value = Duration.zero;
        _isInitialized = true;

        // Start duration counter with proper subscription management
        await _startDurationCounter();

        // Show floating indicator
        if (context.mounted) {
          _showFloatingIndicator(context);
        }
      } else {
        // Stop foreground service if recording failed
        await _stopForegroundService();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('microphone_permission_denied'.tr()),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error starting background recording: $e');

      // Cleanup on error
      await _stopForegroundService();
      _isInitialized = false;

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_starting_recording'.tr()),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Start duration counter with proper subscription management
  static Future<void> _startDurationCounter() async {
    // Cancel existing subscription to prevent leaks
    await _durationSubscription?.cancel();

    _durationSubscription =
        Stream.periodic(
          const Duration(seconds: 1),
          (count) => Duration(seconds: count + 1),
        ).listen(
          (duration) {
            recordDurationNotifier.value = duration;
          },
          onError: (error) {
            debugPrint('Duration counter error: $error');
          },
          cancelOnError: false,
        );
  }

  /// Start foreground service to keep recording alive
  static Future<bool> _startForegroundService(String clientName) async {
    try {
      // Check if service is already running
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }

      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'audio_recording_channel',
          channelName: 'Audio Recording',
          channelDescription: 'Audio recording in progress',
          channelImportance: NotificationChannelImportance.LOW,
          priority: NotificationPriority.LOW,
        ),
        iosNotificationOptions: const IOSNotificationOptions(
          showNotification: true,
          playSound: false,
        ),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.repeat(5000),
          autoRunOnBoot: false,
          autoRunOnMyPackageReplaced: false,
          allowWakeLock: true,
          allowWifiLock: false,
        ),
      );

      await FlutterForegroundTask.startService(
        notificationTitle: 'Audio yozilmoqda',
        notificationText: 'Mijoz: $clientName',
        notificationButtons: [
          const NotificationButton(id: 'stop', text: 'To\'xtatish'),
        ],
        callback: _foregroundTaskCallback,
      );

      // Check if service started successfully
      return await FlutterForegroundTask.isRunningService;
    } catch (e) {
      debugPrint('Error starting foreground service: $e');
      return false;
    }
  }

  /// Stop foreground service safely
  static Future<void> _stopForegroundService() async {
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (e) {
      debugPrint('Error stopping foreground service: $e');
    }
  }

  /// Foreground task callback - keeps service alive
  @pragma('vm:entry-point')
  static void _foregroundTaskCallback() {
    FlutterForegroundTask.setTaskHandler(AudioRecordingTaskHandler());
  }

  /// Show floating recording indicator overlay
  static void _showFloatingIndicator(BuildContext context) {
    try {
      // Remove existing overlay to prevent duplicates
      _overlayEntry?.remove();

      _overlayEntry = OverlayEntry(
        builder: (context) => _FloatingRecordingIndicator(
          onTap: () => _openRecordingDialog(context),
        ),
      );

      Overlay.of(context).insert(_overlayEntry!);
    } catch (e) {
      debugPrint('Error showing floating indicator: $e');
    }
  }

  /// Toggle recording dialog (show if closed, close if open)
  static Future<void> _openRecordingDialog(BuildContext context) async {
    // Check if context is valid and mounted
    if (!context.mounted) {
      debugPrint('Context not mounted, cannot open recording dialog');
      return;
    }

    // Check if client name is available
    if (_currentClientName == null) {
      debugPrint('Client name is null, cannot open recording dialog');
      return;
    }

    try {
      final recorderService = AudioRecorderService();

      // Check if dialog is already open
      if (recorderService.isDialogOpen) {
        // Dialog is open, close it
        Navigator.of(context, rootNavigator: true).pop();
        recorderService.setDialogOpen(false);
        return;
      }

      // Dialog is closed, open it
      recorderService.setDialogOpen(true);
      final result = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => _BackgroundRecordingDialog(
          clientName: _currentClientName!,
          clientId: _currentClientId!,
        ),
      );

      recorderService.setDialogOpen(false);

      if (result != null) {
        // Recording stopped and saved
        await _stopRecording();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('audio_saved'.tr()),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error opening recording dialog: $e');
      // Don't show error snackbar here as context might be invalid
    }
  }

  /// Stop recording and remove indicator
  static Future<void> _stopRecording() async {
    try {
      // Cancel duration subscription to prevent memory leak
      await _durationSubscription?.cancel();
      _durationSubscription = null;

      // Update state
      isRecordingNotifier.value = false;
      recordDurationNotifier.value = Duration.zero;
      _currentClientName = null;
      _currentClientId = null;
      _isInitialized = false;

      // Stop foreground service
      await _stopForegroundService();

      // Remove overlay safely
      _overlayEntry?.remove();
      _overlayEntry?.dispose();
      _overlayEntry = null;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      // Ensure cleanup even on error
      _isInitialized = false;
      _durationSubscription = null;
      _overlayEntry = null;
    }
  }

  /// Cancel recording
  static Future<void> cancelRecording() async {
    try {
      await _recorderService.cancelRecording();
      await _stopRecording();
    } catch (e) {
      debugPrint('Error canceling recording: $e');
      // Ensure cleanup on error
      await _stopRecording();
    }
  }

  /// Dispose all resources - call when app is terminating
  static Future<void> dispose() async {
    try {
      await _durationSubscription?.cancel();
      _durationSubscription = null;

      await _stopForegroundService();

      _overlayEntry?.remove();
      _overlayEntry?.dispose();
      _overlayEntry = null;

      isRecordingNotifier.dispose();
      recordDurationNotifier.dispose();

      _isInitialized = false;
      _currentClientName = null;
      _currentClientId = null;
    } catch (e) {
      debugPrint('Error disposing BackgroundAudioRecorder: $e');
    }
  }
}

/// Foreground task handler for audio recording
class AudioRecordingTaskHandler extends TaskHandler {
  // Timer for updating notification
  Timer? _updateTimer;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    debugPrint('Audio recording foreground task started');

    // Start periodic notification updates
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateNotification();
    });
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    _updateNotification();
  }

  void _updateNotification() {
    try {
      final duration = BackgroundAudioRecorder.recordDurationNotifier.value;
      final minutes = duration.inMinutes.toString().padLeft(2, '0');
      final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

      FlutterForegroundTask.updateService(
        notificationTitle: 'Audio yozilmoqda',
        notificationText: 'Vaqt: $minutes:$seconds',
      );
    } catch (e) {
      debugPrint('Error updating notification: $e');
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    debugPrint('Audio recording foreground task stopped');
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  @override
  void onNotificationButtonPressed(String id) {
    debugPrint('Notification button pressed: $id');

    if (id == 'stop') {
      // Stop recording from notification
      BackgroundAudioRecorder.cancelRecording();
    }
  }

  @override
  void onNotificationPressed() {
    debugPrint('Recording notification tapped');
    // Could open app to recording screen
    FlutterForegroundTask.launchApp('/');
  }
}

/// Confirmation dialog widget
class _RecordingConfirmationDialog extends StatelessWidget {
  final String clientName;

  const _RecordingConfirmationDialog({required this.clientName});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: const Icon(
        Icons.mic_rounded,
        color: AppColors.primaryColor,
        size: 48,
      ),
      title: Text(
        'audio_record_confirm_title'.tr(),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'audio_record_confirm_message'.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_rounded,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    clientName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('cancel'.tr()),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.fiber_manual_record, size: 18),
          label: Text('start_recording'.tr()),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// Floating recording indicator widget with optimized animations
class _FloatingRecordingIndicator extends StatefulWidget {
  final VoidCallback onTap;

  const _FloatingRecordingIndicator({required this.onTap});

  @override
  State<_FloatingRecordingIndicator> createState() =>
      _FloatingRecordingIndicatorState();
}

class _FloatingRecordingIndicatorState
    extends State<_FloatingRecordingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Offset _position = const Offset(20, 100);

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Use Tween for smoother animation
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onTap: () {
          // Check if widget is still mounted before calling callback
          if (mounted) {
            widget.onTap();
          }
        },
        onPanUpdate: (details) {
          if (mounted) {
            setState(() {
              _position = Offset(
                (_position.dx + details.delta.dx).clamp(
                  0.0,
                  screenSize.width - 80,
                ),
                (_position.dy + details.delta.dy).clamp(
                  0.0,
                  screenSize.height - 80,
                ),
              );
            });
          }
        },
        child: Material(
          color: Colors.transparent,
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.all(4 + _pulseAnimation.value * 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade600.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.shade600.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.mic, color: Colors.white, size: 28),
                      Positioned(
                        bottom: 8,
                        child: ValueListenableBuilder<Duration>(
                          valueListenable:
                              BackgroundAudioRecorder.recordDurationNotifier,
                          builder: (context, duration, _) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _formatDuration(duration),
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Background recording dialog with optimized performance
class _BackgroundRecordingDialog extends StatefulWidget {
  final String clientName;
  final int clientId;

  const _BackgroundRecordingDialog({
    required this.clientName,
    required this.clientId,
  });

  @override
  State<_BackgroundRecordingDialog> createState() =>
      _BackgroundRecordingDialogState();
}

class _BackgroundRecordingDialogState extends State<_BackgroundRecordingDialog>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  bool _isStopping = false;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Optimized animations with curves
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _stopRecording() async {
    if (_isStopping) return;

    setState(() => _isStopping = true);

    try {
      final recorderService = AudioRecorderService();
      final path = await recorderService.stopRecording();

      if (path != null) {
        // Save audio metadata to database
        try {
          final file = File(path);
          final fileSize = await file.length();
          final fileName = path.split('/').last;
          final fileExtension = fileName.split('.').last;

          final dbHelper = DatabaseHelperFour.instance;
          await dbHelper.insertAudio({
            'file_path': path,
            'file_name': fileName,
            'client_id': widget.clientId,
            'client_name': widget.clientName,
            'file_size': fileSize,
            'file_extension': fileExtension,
            'created_at': DateTime.now().toIso8601String(),
            'status': 0, // 0 = not uploaded
          });

          debugPrint('Audio saved to database: $fileName');
        } catch (e) {
          debugPrint('Error saving audio to database: $e');
        }

        // Clean up BackgroundAudioRecorder state
        await BackgroundAudioRecorder._stopRecording();

        if (mounted) {
          recorderService.setDialogOpen(false);

          // Get navigator context before popping
          final navigatorContext = Navigator.of(context).overlay?.context;
          Navigator.pop(context);

          // Show dialog with 3 buttons using navigator context
          if (navigatorContext != null) {
            _showAudioSavedDialog(navigatorContext, path, widget.clientId);
          }
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_saving_recording'.tr()),
            backgroundColor: Colors.red.shade700,
          ),
        );
        setState(() => _isStopping = false);
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('error_stopping_recording'.tr()),
            backgroundColor: Colors.red.shade700,
          ),
        );
        setState(() => _isStopping = false);
      }
    }
  }

  void _showAudioSavedDialog(BuildContext ctx, String filePath, int clientId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!ctx.mounted) return;

      showDialog(
        context: ctx,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
          title: Text('audio_saved_successfully'.tr(), textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Send to server button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(dialogContext);

                    // Show loading
                    showDialog(
                      context: ctx,
                      barrierDismissible: false,
                      builder: (loadingCtx) => Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                    // Upload audio
                    final file = File(filePath);
                    final success = await AudioUploadService().uploadAudio(
                      file,
                      clientId: clientId,
                    );

                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop(); // Close loading

                    ScaffoldMessenger.maybeOf(ctx)?.showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                            ? 'audio_upload_success'.tr()
                            : 'audio_upload_error'.tr(),
                        ),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  },
                  icon: Icon(Icons.cloud_upload),
                  label: Text('send_to_server'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              SizedBox(height: 12),

              // Go to audio list button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.of(ctx).push(
                      MaterialPageRoute(
                        builder: (context) => AudioListPage(),
                      ),
                    );
                  },
                  icon: Icon(Icons.list),
                  label: Text('go_to_audio_list'.tr()),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              SizedBox(height: 12),

              // Close button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('close'.tr()),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _cancelRecording() async {
    if (_isStopping) return;

    setState(() => _isStopping = true);

    try {
      await BackgroundAudioRecorder.cancelRecording();

      if (mounted) {
        final recorderService = AudioRecorderService();
        recorderService.setDialogOpen(false);
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error canceling recording: $e');

      if (mounted) {
        setState(() => _isStopping = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.mic,
                        color: colorScheme.onErrorContainer,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'audio_recording'.tr(),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                          ),
                          Text(
                            'Tap save when finished',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Client name
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 20,
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.clientName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryColor,
                              ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Optimized recording indicator with RepaintBoundary
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _scaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.shade600.withOpacity(0.4),
                                    blurRadius: 16,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.mic,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // Timer with RepaintBoundary for optimization
                RepaintBoundary(
                  child: ValueListenableBuilder<Duration>(
                    valueListenable:
                        BackgroundAudioRecorder.recordDurationNotifier,
                    builder: (context, duration, _) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _opacityAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: _opacityAnimation.value,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _formatDuration(duration),
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                    letterSpacing: 2,
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Save button with loading state
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isStopping ? null : _stopRecording,
                    icon: _isStopping
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 22),
                    label: Text(_isStopping ? 'Saving...' : 'save'.tr()),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
