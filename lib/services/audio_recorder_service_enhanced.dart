import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart' as loc;
import 'package:legal_mobile/helper/colors.dart';

/// Enhanced audio recorder service with Material Design 3 improvements
class AudioRecorderServiceEnhanced {
  static final AudioRecorderServiceEnhanced _instance =
      AudioRecorderServiceEnhanced._internal();
  factory AudioRecorderServiceEnhanced() => _instance;
  AudioRecorderServiceEnhanced._internal();

  final _record = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;

  bool get isRecording => _isRecording;
  String? get currentRecordingPath => _currentRecordingPath;

  /// Start recording audio with client name
  Future<bool> startRecording({required String clientName}) async {
    try {
      if (await _record.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final recordingsDir = Directory('${dir.path}/recordings');

        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }

        final dateFormat = DateFormat('dd.MM.yyyy_HH-mm-ss', 'ru_RU');
        final dateStr = dateFormat.format(DateTime.now());
        final fileName = '${clientName}_$dateStr.m4a';

        _currentRecordingPath = '${recordingsDir.path}/$fileName';

        await _record.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _currentRecordingPath!,
        );

        _isRecording = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error starting recording: $e');
      return false;
    }
  }

  /// Stop recording and return file path
  Future<String?> stopRecording() async {
    try {
      await _record.stop();
      _isRecording = false;
      final path = _currentRecordingPath;
      _currentRecordingPath = null;
      return path;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      return null;
    }
  }

  /// Cancel recording and delete the file
  Future<void> cancelRecording() async {
    try {
      await _record.stop();
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
      _isRecording = false;
      _currentRecordingPath = null;
    } catch (e) {
      debugPrint('Error canceling recording: $e');
    }
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    try {
      return await _record.hasPermission();
    } catch (e) {
      debugPrint('Error checking permission: $e');
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    _record.dispose();
  }
}

/// Show enhanced audio recording dialog with Material Design 3 improvements
Future<String?> showEnhancedAudioRecorderDialog(
  BuildContext context, {
  required String clientName,
}) async {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _EnhancedAudioRecorderDialog(clientName: clientName),
  );
}

class _EnhancedAudioRecorderDialog extends StatefulWidget {
  final String clientName;

  const _EnhancedAudioRecorderDialog({required this.clientName});

  @override
  State<_EnhancedAudioRecorderDialog> createState() =>
      _EnhancedAudioRecorderDialogState();
}

class _EnhancedAudioRecorderDialogState
    extends State<_EnhancedAudioRecorderDialog>
    with TickerProviderStateMixin {
  final _recorderService = AudioRecorderServiceEnhanced();
  bool _isRecording = false;
  bool _isLoading = false;
  Duration _recordDuration = Duration.zero;
  Stream<Duration>? _durationStream;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  // Check for reduced motion accessibility setting
  bool get _isReducedMotion => MediaQuery.of(context).disableAnimations;

  @override
  void initState() {
    super.initState();

    // Pulse animation for recording indicator (1 second cycle)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Wave animation for visual feedback (1.5 second cycle)
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation for button press feedback (200ms - Material Design standard)
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    // Only start wave animation if reduced motion is disabled
    if (!_isReducedMotion) {
      _waveController.repeat();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  /// Start recording with loading state and haptic feedback
  Future<void> _startRecording() async {
    // Provide haptic feedback for button press
    HapticFeedback.mediumImpact();

    setState(() => _isLoading = true);

    final success = await _recorderService.startRecording(
      clientName: widget.clientName,
    );

    setState(() => _isLoading = false);

    if (success) {
      // Success haptic feedback
      HapticFeedback.heavyImpact();

      setState(() {
        _isRecording = true;
        _recordDuration = Duration.zero;
      });

      // Start animations only if reduced motion is disabled
      if (!_isReducedMotion) {
        _pulseController.repeat(reverse: true);
      }

      _durationStream = Stream.periodic(
        const Duration(seconds: 1),
        (count) => Duration(seconds: count + 1),
      );
      _durationStream!.listen((duration) {
        if (mounted && _isRecording) {
          setState(() => _recordDuration = duration);
        }
      });
    } else {
      // Error haptic feedback
      HapticFeedback.vibrate();

      if (mounted) {
        _showErrorSnackBar(context, 'microphone_permission_denied'.tr());
      }
    }
  }

  /// Stop recording with loading state and haptic feedback
  Future<void> _stopRecording() async {
    // Provide haptic feedback
    HapticFeedback.mediumImpact();

    setState(() => _isLoading = true);

    final path = await _recorderService.stopRecording();

    setState(() {
      _isRecording = false;
      _isLoading = false;
    });

    _pulseController.stop();
    _pulseController.reset();

    if (mounted && path != null) {
      // Success haptic feedback
      HapticFeedback.lightImpact();
      Navigator.pop(context, path);
    } else if (mounted) {
      _showErrorSnackBar(context, 'failed_to_save_recording'.tr());
    }
  }

  /// Cancel recording with confirmation
  Future<void> _cancelRecording() async {
    // Provide haptic feedback
    HapticFeedback.mediumImpact();

    // Show confirmation if recording is in progress
    if (_isRecording && _recordDuration.inSeconds > 3) {
      final confirmed = await _showCancelConfirmation();
      if (!confirmed) return;
    }

    setState(() => _isLoading = true);

    await _recorderService.cancelRecording();

    setState(() {
      _isRecording = false;
      _isLoading = false;
    });

    _pulseController.stop();
    _pulseController.reset();

    if (mounted) {
      // Light haptic feedback for cancel
      HapticFeedback.lightImpact();
      Navigator.pop(context);
    }
  }

  /// Show cancel confirmation dialog
  Future<bool> _showCancelConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 32,
        ),
        title: Text('discard_recording'.tr()),
        content: Text('discard_recording_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('keep_recording'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('discard'.tr()),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Show error snackbar with proper Material Design 3 styling
  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.onErrorContainer,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Format duration as MM:SS
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryColor,
      brightness: Theme.of(context).brightness,
    );

    return Semantics(
      label: _isRecording
          ? 'audio_recording_in_progress'.tr()
          : 'audio_recorder_dialog'.tr(),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with dynamic title and icon
                _buildHeader(colorScheme),

                const SizedBox(height: 20),

                // Client name chip with gradient background
                _buildClientNameChip(colorScheme),

                const SizedBox(height: 32),

                // Recording state content (idle or recording)
                if (_isRecording)
                  _buildRecordingContent(colorScheme)
                else
                  _buildIdleContent(colorScheme),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build header with adaptive icon and title
  Widget _buildHeader(ColorScheme colorScheme) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          // Icon container with state-based coloring
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isRecording
                  ? colorScheme.errorContainer
                  : colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _isRecording ? Icons.mic : Icons.mic_none_outlined,
              color: _isRecording
                  ? colorScheme.onErrorContainer
                  : colorScheme.onPrimaryContainer,
              size: 24,
              semanticLabel: _isRecording
                  ? 'recording_active'.tr()
                  : 'microphone'.tr(),
            ),
          ),

          const SizedBox(width: 16),

          // Title and subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isRecording ? 'audio_recording'.tr() : 'audio_record'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                if (_isRecording) ...[
                  const SizedBox(height: 4),
                  Text(
                    'tap_stop_when_finished'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build client name chip with gradient and icon
  Widget _buildClientNameChip(ColorScheme colorScheme) {
    return Semantics(
      label: '${'client_name'.tr()}: ${widget.clientName}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor.withValues(alpha: 0.08),
              AppColors.secondaryColor.withValues(alpha: 0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline_rounded,
              size: 20,
              color: AppColors.primaryColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.clientName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                  letterSpacing: 0.1,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build idle state content (before recording)
  Widget _buildIdleContent(ColorScheme colorScheme) {
    return Column(
      children: [
        // Large microphone icon with circular background
        Semantics(
          label: 'ready_to_record'.tr(),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mic_none_rounded,
              size: 80,
              color: AppColors.primaryColor,
              semanticLabel: 'microphone_icon'.tr(),
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Instruction text
        Text(
          'tap_button_to_start'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        // Start recording button with loading state
        _isLoading
            ? SizedBox(
                height: 56,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              )
            : Semantics(
                button: true,
                enabled: true,
                label: 'start_recording_button'.tr(),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: FilledButton.icon(
                    onPressed: () {
                      _scaleController.forward().then((_) {
                        _scaleController.reverse();
                      });
                      _startRecording();
                    },
                    icon: const Icon(Icons.fiber_manual_record, size: 20),
                    label: Text(
                      'start_recording'.tr(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      shadowColor: Colors.red.shade600.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  /// Build recording state content with animations and timer
  Widget _buildRecordingContent(ColorScheme colorScheme) {
    return Column(
      children: [
        // Pulsating recording indicator
        Semantics(
          label: 'recording_indicator'.tr(),
          liveRegion: true,
          child: _isReducedMotion
              ? _buildStaticRecordingIndicator()
              : _buildAnimatedRecordingIndicator(),
        ),

        const SizedBox(height: 24),

        // Waveform visualizer (only if animations enabled)
        if (!_isReducedMotion) _buildWaveformVisualizer(),
        if (!_isReducedMotion) const SizedBox(height: 20),

        // Timer display with blinking dot
        _buildTimerDisplay(colorScheme),

        const SizedBox(height: 32),

        // Action buttons (cancel and save)
        _buildActionButtons(colorScheme),
      ],
    );
  }

  /// Build animated recording indicator (pulse effect)
  Widget _buildAnimatedRecordingIndicator() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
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
                      color: Colors.red.shade600.withValues(alpha: 0.4),
                      blurRadius: 16,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 40),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build static recording indicator (for reduced motion)
  Widget _buildStaticRecordingIndicator() {
    return Container(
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
          ),
          child: const Icon(Icons.mic, color: Colors.white, size: 40),
        ),
      ),
    );
  }

  /// Build waveform visualizer with sine wave animation
  Widget _buildWaveformVisualizer() {
    return Semantics(
      label: 'audio_waveform'.tr(),
      excludeSemantics: true,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(24, (index) {
            return AnimatedBuilder(
              animation: _waveController,
              builder: (context, child) {
                // Create wave effect with phase offset
                final double offset = (index / 24) * 2 * math.pi;
                final double value = math.sin(
                  _waveController.value * 2 * math.pi + offset,
                );
                final double height = 8 + (value.abs() * 42);

                return Container(
                  width: 3,
                  height: height,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.primaryColor.withValues(alpha: 0.6),
                        AppColors.primaryColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }

  /// Build timer display with blinking dot
  Widget _buildTimerDisplay(ColorScheme colorScheme) {
    return Semantics(
      label:
          '${'recording_duration'.tr()}: ${_formatDuration(_recordDuration)}',
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Blinking red dot (only if animations enabled)
            if (!_isReducedMotion)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Opacity(
                    opacity: 0.5 + (_pulseController.value * 0.5),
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
              )
            else
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.red.shade600,
                  shape: BoxShape.circle,
                ),
              ),

            const SizedBox(width: 12),

            // Timer text with tabular figures
            Text(
              _formatDuration(_recordDuration),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
                fontFeatures: [const FontFeature.tabularFigures()],
                letterSpacing: 2,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build action buttons (cancel and save)
  Widget _buildActionButtons(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Cancel button (outlined style)
        Expanded(
          child: Semantics(
            button: true,
            enabled: !_isLoading,
            label: 'cancel_recording_button'.tr(),
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _cancelRecording,
              icon: const Icon(Icons.close_rounded, size: 22),
              label: Text(
                'cancel'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                disabledForegroundColor: colorScheme.onSurface.withValues(
                  alpha: 0.38,
                ),
                side: BorderSide(
                  color: _isLoading
                      ? colorScheme.onSurface.withValues(alpha: 0.12)
                      : colorScheme.error.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Save button (filled style)
        Expanded(
          child: _isLoading
              ? SizedBox(
                  height: 56,
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                )
              : Semantics(
                  button: true,
                  enabled: true,
                  label: 'save_recording_button'.tr(),
                  child: FilledButton.icon(
                    onPressed: _stopRecording,
                    icon: const Icon(Icons.check_rounded, size: 22),
                    label: Text(
                      'save'.tr(),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      shadowColor: AppColors.primaryColor.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
