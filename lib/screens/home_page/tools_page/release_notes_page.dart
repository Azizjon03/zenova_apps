import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Release Notes Page
/// Displays user-facing release notes from assets/notes/ folder
class ReleaseNotesPage extends StatefulWidget {
  const ReleaseNotesPage({super.key});

  @override
  State<ReleaseNotesPage> createState() => _ReleaseNotesPageState();
}

class _ReleaseNotesPageState extends State<ReleaseNotesPage> {
  List<ReleaseNote> _releaseNotes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReleaseNotes();
    });
  }

  Future<void> _loadReleaseNotes() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Get current locale suffix
      final locale = context.locale.languageCode;
      final localeSuffix = locale == 'en' ? '' : '_$locale';

      // Load asset manifest to find all note files
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final allAssets = assetManifest.listAssets();

      // Filter only assets/notes/*.md files
      final noteAssets = allAssets.where((path) =>
        path.startsWith('assets/notes/') && path.endsWith('.md')
      ).toList();

      debugPrint('Found note assets: $noteAssets');

      final List<ReleaseNote> notes = [];

      for (final path in noteAssets) {
        // Skip if it's a localized version but not matching current locale
        if (path.contains('_ru.md') || path.contains('_uz.md') || path.contains('_uk.md')) {
          if (!path.contains('$localeSuffix.md')) continue;
        } else if (localeSuffix.isNotEmpty) {
          // If we need localized version, skip non-localized (English)
          continue;
        }

        try {
          final content = await rootBundle.loadString(path);
          final note = _parseReleaseNote(content, path);
          if (note != null) {
            notes.add(note);
          }
        } catch (e) {
          debugPrint('Error loading note $path: $e');
        }
      }

      // Sort by date descending (newest first)
      notes.sort((a, b) => b.date.compareTo(a.date));

      if (mounted) {
        setState(() {
          _releaseNotes = notes;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading release notes: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Section header mappings for different languages
  static const _versionHeaders = ['Version', 'Versiya', 'Версия'];
  static const _dateHeaders = ['Release Date', 'Chiqarilgan sana', 'Дата выпуска', 'Чиқарилган сана'];
  static const _whatsNewHeaders = ["What's New", 'Yangi narsalar', 'Что нового', 'Янги нарсалар'];
  static const _newFeaturesHeaders = ['New Features', 'Yangi imkoniyatlar', 'Новые возможности', 'Янги имкониятлар'];
  static const _improvementsHeaders = ['Improvements', 'Yaxshilanishlar', 'Улучшения', 'Яхшиланишлар'];
  static const _bugFixesHeaders = ['Bug Fixes', 'Xatolarni tuzatish', 'Исправления ошибок', 'Хатоларни тузатиш'];
  static const _userNotesHeaders = ['User Notes', 'Foydalanuvchi uchun eslatmalar', 'Примечания', 'Фойдаланувчи учун эслатмалар'];

  ReleaseNote? _parseReleaseNote(String content, String path) {
    try {
      // Extract version
      final version = _extractHeaderValue(content, _versionHeaders) ?? 'Unknown';

      // Extract date
      final dateStr = _extractHeaderValue(content, _dateHeaders) ?? '';
      DateTime date;
      try {
        date = DateTime.parse(dateStr);
      } catch (_) {
        // Try to extract from filename
        final fileNameMatch = RegExp(r'(\d{4}-\d{2}-\d{2})').firstMatch(path);
        date = fileNameMatch != null
            ? DateTime.parse(fileNameMatch.group(1)!)
            : DateTime.now();
      }

      // Extract What's New
      final whatsNew = _extractSectionContent(content, _whatsNewHeaders);

      // Extract sections
      final newFeatures = _extractSectionList(content, _newFeaturesHeaders);
      final improvements = _extractSectionList(content, _improvementsHeaders);
      final bugFixes = _extractSectionList(content, _bugFixesHeaders);
      final userNotes = _extractSectionList(content, _userNotesHeaders);

      return ReleaseNote(
        version: version,
        date: date,
        whatsNew: whatsNew,
        newFeatures: newFeatures,
        improvements: improvements,
        bugFixes: bugFixes,
        userNotes: userNotes,
      );
    } catch (e) {
      debugPrint('Error parsing release note: $e');
      return null;
    }
  }

  String? _extractHeaderValue(String content, List<String> headers) {
    for (final header in headers) {
      final match = RegExp('## $header\\s*\\n([^\\n]+)').firstMatch(content);
      if (match != null) {
        return match.group(1)?.trim();
      }
    }
    return null;
  }

  String _extractSectionContent(String content, List<String> headers) {
    for (final header in headers) {
      final match = RegExp('## $header\\s*\\n([^#]+)').firstMatch(content);
      if (match != null) {
        return match.group(1)?.trim() ?? '';
      }
    }
    return '';
  }

  List<String> _extractSectionList(String content, List<String> headers) {
    for (final header in headers) {
      final sectionMatch = RegExp('## $header\\s*\\n([^#]+)').firstMatch(content);
      if (sectionMatch != null) {
        final sectionContent = sectionMatch.group(1) ?? '';
        final lines = sectionContent
            .split('\n')
            .where((line) => line.trim().startsWith('-'))
            .map((line) => line.trim().substring(1).trim())
            .where((line) => line.isNotEmpty)
            .toList();
        return lines;
      }
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'release_notes'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      body: _buildBody(theme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'error_loading_notes'.tr(),
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadReleaseNotes,
                icon: const Icon(Icons.refresh),
                label: Text('retry'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    if (_releaseNotes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notes_rounded, size: 64, color: colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                'no_release_notes'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReleaseNotes,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _releaseNotes.length,
        itemBuilder: (context, index) {
          final note = _releaseNotes[index];
          return _buildReleaseNoteCard(note, theme, colorScheme, index == 0);
        },
      ),
    );
  }

  Widget _buildReleaseNoteCard(
    ReleaseNote note,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isLatest,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: isLatest ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isLatest
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: isLatest,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isLatest
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isLatest ? Icons.new_releases_rounded : Icons.update_rounded,
              color: isLatest ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
          ),
          title: Row(
            children: [
              Text(
                'v${note.version}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isLatest ? colorScheme.primary : null,
                ),
              ),
              if (isLatest) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'latest'.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(
            DateFormat('dd MMM yyyy', context.locale.languageCode).format(note.date),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          children: [
            // What's New summary
            if (note.whatsNew.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  note.whatsNew,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // New Features
            if (note.newFeatures.isNotEmpty)
              _buildSection(
                theme,
                colorScheme,
                icon: Icons.star_rounded,
                iconColor: Colors.amber,
                title: 'new_features'.tr(),
                items: note.newFeatures,
              ),

            // Improvements
            if (note.improvements.isNotEmpty)
              _buildSection(
                theme,
                colorScheme,
                icon: Icons.trending_up_rounded,
                iconColor: Colors.green,
                title: 'improvements'.tr(),
                items: note.improvements,
              ),

            // Bug Fixes
            if (note.bugFixes.isNotEmpty)
              _buildSection(
                theme,
                colorScheme,
                icon: Icons.bug_report_rounded,
                iconColor: Colors.orange,
                title: 'bug_fixes'.tr(),
                items: note.bugFixes,
              ),

            // User Notes
            if (note.userNotes.isNotEmpty)
              _buildSection(
                theme,
                colorScheme,
                icon: Icons.info_outline_rounded,
                iconColor: colorScheme.primary,
                title: 'user_notes'.tr(),
                items: note.userNotes,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    ThemeData theme,
    ColorScheme colorScheme, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<String> items,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(left: 28, bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorScheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

/// Model for release note data
class ReleaseNote {
  final String version;
  final DateTime date;
  final String whatsNew;
  final List<String> newFeatures;
  final List<String> improvements;
  final List<String> bugFixes;
  final List<String> userNotes;

  ReleaseNote({
    required this.version,
    required this.date,
    required this.whatsNew,
    required this.newFeatures,
    required this.improvements,
    required this.bugFixes,
    required this.userNotes,
  });
}
