import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart' as loc;
import '../../services/audio_upload_service.dart';
import '../../helper/db_helper.dart';

class AudioListPage extends StatefulWidget {
  const AudioListPage({super.key});

  @override
  State<AudioListPage> createState() => _AudioListPageState();
}

class _AudioListPageState extends State<AudioListPage> {
  final _player = AudioPlayer();
  List<AudioFile> _audioFiles = [];
  String? _currentPlayingPath;
  bool _isLoading = true;
  final Set<String> _uploadingFiles = {};

  // Audio playback state tracking
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadAudioFiles();
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    // Listen for playback completion
    _player.onPlayerComplete.listen((_) {
      setState(() {
        _currentPlayingPath = null;
        _currentPosition = Duration.zero;
        _totalDuration = Duration.zero;
      });
    });

    // Listen for position changes
    _player.onPositionChanged.listen((position) {
      setState(() => _currentPosition = position);
    });

    // Listen for duration changes
    _player.onDurationChanged.listen((duration) {
      setState(() => _totalDuration = duration);
    });
  }

  Future<void> _loadAudioFiles() async {
    setState(() => _isLoading = true);
    try {
      final dbHelper = DatabaseHelperFour.instance;
      final audioRecords = await dbHelper.fetchAllAudios();

      _audioFiles = audioRecords.map((record) {
        return AudioFile(
          id: record['id'] as int,
          path: record['file_path'] as String,
          name: record['file_name'] as String,
          clientName: record['client_name'] as String,
          clientId: record['client_id'] as int,
          createdAt: DateTime.parse(record['created_at'] as String),
          size: record['file_size'] as int,
          fileExtension: record['file_extension'] as String,
          status: record['status'] as int,
          uploadedAt: record['uploaded_at'] != null
              ? DateTime.parse(record['uploaded_at'] as String)
              : null,
        );
      }).toList();

      // Sort by creation date, newest first
      _audioFiles.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      debugPrint('Error loading audio files from database: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _playPauseAudio(String path) async {
    try {
      if (_currentPlayingPath == path) {
        await _player.stop();
        setState(() {
          _currentPlayingPath = null;
          _currentPosition = Duration.zero;
          _totalDuration = Duration.zero;
        });
      } else {
        await _player.stop();
        await _player.play(DeviceFileSource(path));
        setState(() => _currentPlayingPath = path);
      }
    } catch (e) {
      if (mounted) {
        final colorScheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xatolik: $e'),
            backgroundColor: colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _uploadAudio(AudioFile audio) async {
    setState(() => _uploadingFiles.add(audio.path));

    try {
      final file = File(audio.path);
      // Pass client ID from database to avoid parsing errors
      final success = await AudioUploadService().uploadAudio(file, clientId: audio.clientId);

      if (success) {
        // Update database status
        final dbHelper = DatabaseHelperFour.instance;
        await dbHelper.updateAudioStatus(audio.id, 1);

        // Delete the database record and file
        await dbHelper.deleteAudio(audio.id);
        if (await file.exists()) {
          await file.delete();
        }

        // Refresh list
        await _loadAudioFiles();

        if (mounted) {
          final colorScheme = Theme.of(context).colorScheme.copyWith(
            primaryContainer: Colors.green.shade100,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${audio.clientName} - ${'audio_upload_success'.tr()}',
              ),
              backgroundColor: colorScheme.primaryContainer,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        throw Exception('f_error'.tr());
      }
    } catch (e) {
      if (mounted) {
        final colorScheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'audio_upload_error'.tr()}: $e'),
            backgroundColor: colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => _uploadingFiles.remove(audio.path));
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        title: Text(
          'audio_recordings'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onPrimary),
      ),
      body: _isLoading
          ? _buildLoadingState(colorScheme)
          : _audioFiles.isEmpty
          ? _buildEmptyState(theme, colorScheme)
          : _buildAudioList(theme, colorScheme),
    );
  }

  Widget _buildLoadingState(ColorScheme colorScheme) {
    return Center(child: CircularProgressIndicator(color: colorScheme.primary));
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainer,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mic_none_rounded,
                size: 80,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 24),
              Text(
                'no_audio_found'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'no_audio_message'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioList(ThemeData theme, ColorScheme colorScheme) {
    return RefreshIndicator(
      color: colorScheme.primary,
      onRefresh: _loadAudioFiles,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _audioFiles.length,
        itemBuilder: (context, index) {
          final audio = _audioFiles[index];
          final isPlaying = _currentPlayingPath == audio.path;
          final isUploading = _uploadingFiles.contains(audio.path);

          return Semantics(
            label:
                'Audio recording for ${audio.clientName}, recorded on ${DateFormat('dd.MM.yyyy HH:mm').format(audio.createdAt)}',
            child: Card(
              elevation: isPlaying ? 2 : 1,
              surfaceTintColor: colorScheme.surfaceTint,
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress indicator at top of card when playing
                  if (isPlaying && _totalDuration.inSeconds > 0)
                    LinearProgressIndicator(
                      value:
                          _currentPosition.inSeconds / _totalDuration.inSeconds,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      color: colorScheme.primary,
                      minHeight: 3,
                    ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with avatar and info
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isPlaying
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              radius: 24,
                              child: Icon(
                                isPlaying
                                    ? Icons.graphic_eq_rounded
                                    : Icons.audiotrack_rounded,
                                color: isPlaying
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    audio.clientName,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onSurface,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 14,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormat(
                                          'dd.MM.yyyy HH:mm',
                                          'ru_RU',
                                        ).format(audio.createdAt),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.storage_rounded,
                                        size: 14,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatFileSize(audio.size),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Playback time display when playing
                        if (isPlaying && _totalDuration.inSeconds > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${_formatDuration(_currentPosition)} / ${_formatDuration(_totalDuration)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // Action buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Play/Stop button
                            Semantics(
                              button: true,
                              label: isPlaying ? 'Stop audio' : 'Play audio',
                              child: IconButton(
                                icon: Icon(
                                  isPlaying
                                      ? Icons.stop_circle_rounded
                                      : Icons.play_circle_rounded,
                                  size: 40,
                                ),
                                color: colorScheme.primary,
                                onPressed: () => _playPauseAudio(audio.path),
                                tooltip: isPlaying ? 'Stop' : 'Play',
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Upload button
                            Semantics(
                              button: true,
                              label: 'Upload audio to server',
                              child: isUploading
                                  ? Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.secondary,
                                        ),
                                      ),
                                    )
                                  : IconButton(
                                      icon: const Icon(
                                        Icons.cloud_upload_rounded,
                                        size: 32,
                                      ),
                                      color: colorScheme.secondary,
                                      onPressed: () => _uploadAudio(audio),
                                      tooltip: 'Upload',
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class AudioFile {
  final int id;
  final String path;
  final String name;
  final String clientName;
  final int clientId;
  final DateTime createdAt;
  final int size;
  final String fileExtension;
  final int status; // 0 = not uploaded, 1 = uploaded
  final DateTime? uploadedAt;

  AudioFile({
    required this.id,
    required this.path,
    required this.name,
    required this.clientName,
    required this.clientId,
    required this.createdAt,
    required this.size,
    required this.fileExtension,
    required this.status,
    this.uploadedAt,
  });
}
