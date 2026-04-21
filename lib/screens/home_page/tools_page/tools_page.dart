import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/db_helper.dart';
import 'package:legal_mobile/screens/audios/audio_list_page.dart';
import 'package:legal_mobile/screens/obhod_tasks_page.dart';
import 'package:legal_mobile/screens/check_tasks_page.dart';
import 'package:legal_mobile/screens/profile/widgets/profile_navigation_item.dart';
import 'package:legal_mobile/screens/sent_checks/page/sent_checks_page.dart';
import 'package:legal_mobile/screens/home_page/tools_page/release_notes_page.dart';
import 'package:legal_mobile/screens/home_page/tools_page/unsent_tree_actions_page.dart';
import 'package:legal_mobile/services/environment_manager.dart';

/// Tools page displaying utility navigation options.
///
/// This page provides quick access to:
/// - Unsent tasks (local tasks awaiting sync)
/// - Audio recordings
@RoutePage()
class ToolsPage extends StatefulWidget {
  const ToolsPage({super.key});

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  int _unsentTasksCount = 0;
  int _unsentAudiosCount = 0;
  int _unsentChecksCount = 0;
  int _unsentTreeActionsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnsentCounts();
  }

  Future<void> _loadUnsentCounts() async {
    try {
      // Get unsent tasks count
      final dbHelperThree = DatabaseHelperThree.instance;
      final unsentTasks = await dbHelperThree.queryNotSentFormsLocal();

      // Get unsent audios count
      final dbHelperFour = DatabaseHelperFour.instance;
      final unsentAudios = await dbHelperFour.getUnuploadedAudios();

      // Get unsent checks count
      final dbHelperCheckFiles = DatabaseHelperCheckFiles.instance;
      final unsentChecks = await dbHelperCheckFiles.fetchUnsyncedCheckFiles();

      // Get unsent tree actions count
      final dbHelperTreeActions = DatabaseHelperTreeActions.instance;
      final unsentTreeActions = await dbHelperTreeActions.getUnsyncedCount();

      if (mounted) {
        setState(() {
          _unsentTasksCount = unsentTasks.length;
          _unsentAudiosCount = unsentAudios.length;
          _unsentChecksCount = unsentChecks.length;
          _unsentTreeActionsCount = unsentTreeActions;
        });
      }
    } catch (e) {
      debugPrint('Error loading unsent counts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "tools_title".tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'tools_section_title'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),

            // Navigation items
            ProfileNavigationItem(
              title: 'unsent_task'.tr(),
              leadingIcon: Icons.pending_actions_rounded,
              trailing: _unsentTasksCount > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _unsentTasksCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurfaceVariant),
                      ],
                    )
                  : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ObhodTasksPage()),
                ).then((_) => _loadUnsentCounts());
              },
            ),
            const SizedBox(height: 8),

            ProfileNavigationItem(
              title: 'unsent_checks'.tr(),
              leadingIcon: Icons.receipt_outlined,
              iconColor: Colors.purple,
              trailing: _unsentChecksCount > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _unsentChecksCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurfaceVariant),
                      ],
                    )
                  : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckTasksPage()),
                ).then((_) => _loadUnsentCounts());
              },
            ),
            const SizedBox(height: 8),

            ProfileNavigationItem(
              title: 'audio_recordings'.tr(),
              leadingIcon: Icons.audiotrack_rounded,
              iconColor: colorScheme.primary,
              trailing: _unsentAudiosCount > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _unsentAudiosCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurfaceVariant),
                      ],
                    )
                  : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AudioListPage(),
                  ),
                ).then((_) => _loadUnsentCounts());
              },
            ),
            const SizedBox(height: 8),

            ProfileNavigationItem(
              title: 'unsent_actions'.tr(),
              leadingIcon: Icons.account_tree_rounded,
              iconColor: Colors.indigo,
              trailing: _unsentTreeActionsCount > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.indigo,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _unsentTreeActionsCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurfaceVariant),
                      ],
                    )
                  : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UnsentTreeActionsPage(),
                  ),
                ).then((_) => _loadUnsentCounts());
              },
            ),
            const SizedBox(height: 8),

            ProfileNavigationItem(
              title: 'sent_checks'.tr(),
              leadingIcon: Icons.receipt_long_rounded,
              iconColor: colorScheme.tertiary,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SentChecksPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),

            // Release notes - only visible in test mode
            if (EnvironmentManager().isTestMode) ...[
              ProfileNavigationItem(
                title: 'release_notes'.tr(),
                leadingIcon: Icons.new_releases_rounded,
                iconColor: Colors.teal,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReleaseNotesPage(),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
