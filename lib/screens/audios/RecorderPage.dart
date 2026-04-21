import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart' as loc;

class RecorderPage extends StatefulWidget {
  const RecorderPage({super.key});

  @override
  State<RecorderPage> createState() => _RecorderPageState();
}

class _RecorderPageState extends State<RecorderPage> {
  final _record = AudioRecorder();
  final _player = AudioPlayer();
  List<AudioFile> _audioFiles = [];
  String? _currentPlayingPath;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAudioFiles();
    _player.onPlayerComplete.listen((_) {
      setState(() => _currentPlayingPath = null);
    });
  }

  Future<void> _loadAudioFiles() async {
    setState(() => _isLoading = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${dir.path}/recordings');

      if (!await audioDir.exists()) {
        await audioDir.create(recursive: true);
      }

      final files = audioDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.m4a'))
          .toList();

      _audioFiles = files.map((file) {
        final stat = file.statSync();
        return AudioFile(
          path: file.path,
          name: file.path.split(Platform.pathSeparator).last,
          createdAt: stat.modified,
          size: stat.size,
        );
      }).toList();

      _audioFiles.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      debugPrint('Error loading audio files: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _deleteAudio(String path) async {
    try {
      if (_currentPlayingPath == path) {
        await _player.stop();
        _currentPlayingPath = null;
      }
      await File(path).delete();
      await _loadAudioFiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('audio_deleted'.tr())),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('f_error'.tr())),
        );
      }
    }
  }

  Future<void> _playPauseAudio(String path) async {
    try {
      if (_currentPlayingPath == path) {
        await _player.stop();
        setState(() => _currentPlayingPath = null);
      } else {
        await _player.stop();
        await _player.play(DeviceFileSource(path));
        setState(() => _currentPlayingPath = path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('f_error'.tr())),
        );
      }
    }
  }

  void _openRecordingDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RecordingWidget(
        onRecordingComplete: _loadAudioFiles,
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _record.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('audio_recordings'.tr(), style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _audioFiles.isEmpty
              ? _buildEmptyState()
              : _buildAudioList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRecordingDialog,
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.mic, color: Colors.white),
        label: Text('audio_record'.tr(), style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mic_none, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'no_audio_found'.tr(),
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'no_audio_message'.tr(),
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAudioList() {
    return RefreshIndicator(
      onRefresh: _loadAudioFiles,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _audioFiles.length,
        itemBuilder: (context, index) {
          final audio = _audioFiles[index];
          final isPlaying = _currentPlayingPath == audio.path;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isPlaying ? Colors.blue : Colors.grey[300],
                child: Icon(
                  isPlaying ? Icons.stop : Icons.audiotrack,
                  color: isPlaying ? Colors.white : Colors.grey[700],
                ),
              ),
              title: Text(
                _formatFileName(audio.name),
                style: const TextStyle(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd.MM.yyyy HH:mm').format(audio.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    _formatFileSize(audio.size),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      isPlaying ? Icons.stop_circle : Icons.play_circle_filled,
                      color: Colors.blue,
                      size: 32,
                    ),
                    onPressed: () => _playPauseAudio(audio.path),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _showDeleteDialog(audio),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatFileName(String name) {
    return name.replaceAll('record_', '').replaceAll('.m4a', '');
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _showDeleteDialog(AudioFile audio) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_audio'.tr()),
        content: Text('delete_audio_confirmation'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('delete_button_cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAudio(audio.path);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('delete_audio_confirm'.tr()),
          ),
        ],
      ),
    );
  }
}

class AudioFile {
  final String path;
  final String name;
  final DateTime createdAt;
  final int size;

  AudioFile({
    required this.path,
    required this.name,
    required this.createdAt,
    required this.size,
  });
}

class RecordingWidget extends StatefulWidget {
  final VoidCallback onRecordingComplete;

  const RecordingWidget({super.key, required this.onRecordingComplete});

  @override
  State<RecordingWidget> createState() => _RecordingWidgetState();
}

class _RecordingWidgetState extends State<RecordingWidget> {
  final _record = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;
  Duration _recordDuration = Duration.zero;
  Stream<Duration>? _durationStream;

  @override
  void dispose() {
    _record.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _record.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final recordingsDir = Directory('${dir.path}/recordings');

        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }

        _currentRecordingPath =
            '${recordingsDir.path}/record_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _record.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _currentRecordingPath!,
        );

        setState(() {
          _isRecording = true;
          _recordDuration = Duration.zero;
        });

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
            SnackBar(content: Text('microphone_permission_denied'.tr())),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('f_error'.tr())),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _record.stop();
      setState(() => _isRecording = false);
      widget.onRecordingComplete();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('audio_saved'.tr())),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('f_error'.tr())),
        );
      }
    }
  }

  Future<void> _cancelRecording() async {
    try {
      await _record.stop();
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
      setState(() => _isRecording = false);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('f_error'.tr())),
        );
      }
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _isRecording ? 'audio_recording'.tr() : 'audio_record'.tr(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 32),
            if (_isRecording) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _formatDuration(_recordDuration),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _cancelRecording,
                    icon: const Icon(Icons.close, color: Colors.white),
                    label: Text(
                      'cancel_recording'.tr(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _stopRecording,
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'save_recording'.tr(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Icon(Icons.mic, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _startRecording,
                icon: const Icon(Icons.fiber_manual_record, color: Colors.white),
                label: Text(
                  'start_recording'.tr(),
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
