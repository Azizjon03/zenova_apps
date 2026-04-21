import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart' as loc;
import 'package:legal_mobile/helper/colors.dart';

class AudioRecorderService {
  static final AudioRecorderService _instance = AudioRecorderService._internal();
  factory AudioRecorderService() => _instance;
  AudioRecorderService._internal();

  final _record = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;
  bool _isDialogOpen = false;

  bool get isRecording => _isRecording;
  String? get currentRecordingPath => _currentRecordingPath;
  bool get isDialogOpen => _isDialogOpen;

  /// Start recording audio with client name and client ID
  Future<bool> startRecording({required String clientName, required int clientId}) async {
    try {
      if (await _record.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final recordingsDir = Directory('${dir.path}/recordings');

        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }

        final dateFormat = DateFormat('dd.MM.yyyy_HH-mm-ss', 'ru_RU');
        final dateStr = dateFormat.format(DateTime.now());
        final fileName = '${clientName}_${clientId}_$dateStr.mp3';

        _currentRecordingPath = '${recordingsDir.path}/$fileName';

        await _record.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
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

  /// Set dialog open state
  void setDialogOpen(bool isOpen) {
    _isDialogOpen = isOpen;
  }

  /// Dispose resources
  void dispose() {
    _record.dispose();
  }
}

/// Toggle audio recording dialog (show if closed, close if open)
Future<String?> toggleAudioRecorderDialog(
  BuildContext context, {
  required String clientName,
  required int clientId,
}) async {
  final service = AudioRecorderService();

  if (service.isDialogOpen) {
    // Dialog is open, close it
    Navigator.of(context, rootNavigator: true).pop();
    service.setDialogOpen(false);
    return null;
  } else {
    // Dialog is closed, open it
    service.setDialogOpen(true);
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AudioRecorderDialog(
        clientName: clientName,
        clientId: clientId,
      ),
    );
    service.setDialogOpen(false);
    return result;
  }
}

/// Show audio recording dialog
Future<String?> showAudioRecorderDialog(
  BuildContext context, {
  required String clientName,
  required int clientId,
}) async {
  final service = AudioRecorderService();
  service.setDialogOpen(true);
  final result = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _AudioRecorderDialog(
      clientName: clientName,
      clientId: clientId,
    ),
  );
  service.setDialogOpen(false);
  return result;
}

class _AudioRecorderDialog extends StatefulWidget {
  final String clientName;
  final int clientId;

  const _AudioRecorderDialog({
    required this.clientName,
    required this.clientId,
  });

  @override
  State<_AudioRecorderDialog> createState() => _AudioRecorderDialogState();
}

class _AudioRecorderDialogState extends State<_AudioRecorderDialog>
    with TickerProviderStateMixin {
  final _recorderService = AudioRecorderService();
  bool _isRecording = false;
  Duration _recordDuration = Duration.zero;
  Stream<Duration>? _durationStream;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for recording indicator
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Wave animation for visual feedback
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final success = await _recorderService.startRecording(
      clientName: widget.clientName,
      clientId: widget.clientId,
    );

    if (success) {
      setState(() {
        _isRecording = true;
        _recordDuration = Duration.zero;
      });

      _pulseController.repeat(reverse: true);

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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('microphone_permission_denied'.tr()),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    final path = await _recorderService.stopRecording();
    setState(() => _isRecording = false);
    _pulseController.stop();
    _pulseController.reset();

    if (mounted && path != null) {
      _recorderService.setDialogOpen(false);
      Navigator.pop(context, path);
    }
  }

  Future<void> _cancelRecording() async {
    await _recorderService.cancelRecording();
    setState(() => _isRecording = false);
    _pulseController.stop();
    _pulseController.reset();

    if (mounted) {
      _recorderService.setDialogOpen(false);
      Navigator.pop(context);
    }
  }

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
      brightness: Brightness.light,
    );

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
              color: Colors.black.withValues(alpha: 0.15),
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
                // Header with title
                _buildHeader(colorScheme),

                const SizedBox(height: 20),

                // Client name chip
                _buildClientNameChip(colorScheme),

                const SizedBox(height: 32),

                // Recording state content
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

  Widget _buildHeader(ColorScheme colorScheme) {
    return Row(
      children: [
        // Icon with colored background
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
          ),
        ),

        const SizedBox(width: 16),

        // Title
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
                ),
              ),
              if (_isRecording)
                Text(
                  'Tap stop when finished',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClientNameChip(ColorScheme colorScheme) {
    return Container(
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
            Icons.person_outline,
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
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleContent(ColorScheme colorScheme) {
    return Column(
      children: [
        // Large microphone icon with subtle animation
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.mic_none_rounded,
            size: 80,
            color: AppColors.primaryColor,
          ),
        ),

        const SizedBox(height: 32),

        // Instruction text
        Text(
          'Tap the button to start recording',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        // Record button - Filled button with icon
        FilledButton.icon(
          onPressed: _startRecording,
          icon: const Icon(Icons.fiber_manual_record, size: 20),
          label: Text(
            'Start Recording',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
            shadowColor: Colors.red.shade600.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingContent(ColorScheme colorScheme) {
    return Column(
      children: [
        // Recording indicator with pulse animation
        AnimatedBuilder(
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

        const SizedBox(height: 24),

        // Visual waveform representation
        _buildWaveformVisualizer(),

        const SizedBox(height: 20),

        // Timer display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pulsating red dot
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
              ),

              const SizedBox(width: 12),

              // Timer text
              Text(
                _formatDuration(_recordDuration),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                  fontFeatures: [const FontFeature.tabularFigures()],
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        // Action buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Cancel button - Outlined style
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _cancelRecording,
                icon: const Icon(Icons.close_rounded, size: 22),
                label: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(
                    color: colorScheme.error.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Stop button - Filled style
            Expanded(
              child: FilledButton.icon(
                onPressed: _stopRecording,
                icon: const Icon(Icons.check_rounded, size: 22),
                label: const Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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
                  shadowColor: AppColors.primaryColor.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWaveformVisualizer() {
    // Simple animated waveform bars for visual feedback
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(24, (index) {
          return AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              // Create wave effect with varying heights
              final double offset = (index / 24) * 2 * math.pi;
              final double value = math.sin(_waveController.value * 2 * math.pi + offset);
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
    );
  }
}
