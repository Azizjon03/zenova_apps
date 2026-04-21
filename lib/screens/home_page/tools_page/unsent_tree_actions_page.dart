import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/helper/db_helper.dart';
import 'package:legal_mobile/screens/tree_actions/data/tree_actions_data.dart';
import 'package:legal_mobile/screens/tree_actions/model/tree_action_selection.dart';
import 'package:legal_mobile/services/storage_service.dart';

/// Page to display and manage unsent tree actions
class UnsentTreeActionsPage extends StatefulWidget {
  const UnsentTreeActionsPage({super.key});

  @override
  State<UnsentTreeActionsPage> createState() => _UnsentTreeActionsPageState();
}

class _UnsentTreeActionsPageState extends State<UnsentTreeActionsPage> {
  final DatabaseHelperTreeActions _dbHelper = DatabaseHelperTreeActions.instance;
  List<TreeActionSelection> _unsentActions = [];
  bool _isLoading = true;
  final Set<int> _sendingIds = {};

  @override
  void initState() {
    super.initState();
    _loadUnsentActions();
  }

  Future<void> _loadUnsentActions() async {
    setState(() => _isLoading = true);
    try {
      final actions = await _dbHelper.fetchUnsyncedSelections();
      if (mounted) {
        setState(() {
          _unsentActions = actions;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading unsent actions: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendAction(TreeActionSelection action) async {
    if (action.id == null || _sendingIds.contains(action.id)) return;

    setState(() => _sendingIds.add(action.id!));

    try {
      final user = await StorageService().getUser();
      final userId = user?['id'];

      final now = DateTime.now();
      final startDate = action.promiseDate ?? now;
      final formattedStartDate =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')} ${startDate.hour.toString().padLeft(2, '0')}:${startDate.minute.toString().padLeft(2, '0')}:00';

      // Helper to get value or null if empty
      String? nullIfEmpty(String? value) =>
          (value != null && value.isNotEmpty) ? value : null;

      final description = nullIfEmpty(action.comment);

      final body = <String, dynamic>{
        'task_type': action.level2Name ?? action.level1Name,
        'start_date': formattedStartDate,
        'sub_task': nullIfEmpty(action.level3Name),
        'type': action.sheetType.name,
        'phone_owner_type_id': TreeActionsData.getPhoneOwnerTypeApiId(action.level1Id),
        'phone_number': nullIfEmpty(action.extraPhoneNumbers?.isNotEmpty == true ? action.extraPhoneNumbers!.first : null),
        'client_id': action.clientId,
        'contract_id': action.contractId,
        'company_id': action.companyId,
        'originator_type': 'user',
        'originator_user_id': userId,
        'originator_external_id': null,
        'user_id': userId,
        'address_type': nullIfEmpty(action.selectedAddressName),
        'notification_type': nullIfEmpty(action.notificationTypeName),
      };

      // Only add description if it has a value
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }

      final apiHelper = ApiHelper();
      final response = await apiHelper.post('/calls/tasks/create', body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // First mark as synced to prevent duplicate submissions
        await _dbHelper.markAsSynced(action.id!);
        // Then delete the record (safe since already marked as synced)
        try {
          await _dbHelper.deleteSelection(action.id!);
        } catch (e) {
          // If deletion fails, the record is still marked as synced
          debugPrint('Warning: Failed to delete synced action: $e');
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('action_sent_success'.tr()),
              backgroundColor: Colors.green,
            ),
          );
          _loadUnsentActions();
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error sending action: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('action_send_failed'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sendingIds.remove(action.id));
      }
    }
  }

  Future<void> _sendAllActions() async {
    for (final action in _unsentActions) {
      if (action.id != null && !_sendingIds.contains(action.id)) {
        try {
          await _sendAction(action);
        } catch (e) {
          // Xato bo'lsa ham keyingi actionlarga davom etadi
          debugPrint('Failed to send action ${action.id}: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'unsent_actions'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 2,
        actions: [
          if (_unsentActions.isNotEmpty)
            TextButton.icon(
              onPressed: _sendingIds.isEmpty ? _sendAllActions : null,
              icon: const Icon(Icons.send_rounded),
              label: Text('send_all'.tr()),
            ),
        ],
      ),
      body: _buildBody(theme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_unsentActions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 64,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'no_unsent_actions'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'all_actions_synced'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.outline,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUnsentActions,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _unsentActions.length,
        itemBuilder: (context, index) {
          final action = _unsentActions[index];
          return _buildActionCard(action, theme, colorScheme);
        },
      ),
    );
  }

  Widget _buildActionCard(
    TreeActionSelection action,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final isSending = _sendingIds.contains(action.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                _buildSheetTypeIcon(action.sheetType, colorScheme),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.sheetType.translationKey.tr(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm').format(action.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                // Action button
                if (isSending)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    icon: Icon(
                      Icons.send_rounded,
                      color: colorScheme.primary,
                    ),
                    onPressed: () => _sendAction(action),
                    tooltip: 'send'.tr(),
                  ),
              ],
            ),
            const Divider(height: 24),
            // Selection path
            if (action.selectionSummary.isNotEmpty) ...[
              _buildInfoRow(
                theme,
                colorScheme,
                icon: Icons.account_tree_rounded,
                label: 'selection'.tr(),
                value: action.selectionSummary,
              ),
              const SizedBox(height: 8),
            ],
            // Client ID
            _buildInfoRow(
              theme,
              colorScheme,
              icon: Icons.person_outline_rounded,
              label: 'client_id'.tr(),
              value: action.clientId.toString(),
            ),
            // Contract ID and Number
            if (action.contractId != null) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                theme,
                colorScheme,
                icon: Icons.description_outlined,
                label: 'contract'.tr(),
                value: action.contractNumber != null
                    ? '${action.contractNumber} (ID: ${action.contractId})'
                    : action.contractId.toString(),
              ),
            ],
            // Comment
            if (action.comment != null && action.comment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                theme,
                colorScheme,
                icon: Icons.comment_outlined,
                label: 'comment'.tr(),
                value: action.comment!,
              ),
            ],
            // Promise date
            if (action.promiseDate != null) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                theme,
                colorScheme,
                icon: Icons.event_rounded,
                label: 'promise_date'.tr(),
                value: DateFormat('dd.MM.yyyy HH:mm').format(action.promiseDate!),
              ),
            ],
            // Address
            if (action.selectedAddressName != null) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                theme,
                colorScheme,
                icon: Icons.location_on_outlined,
                label: 'address'.tr(),
                value: action.selectedAddressName!.tr(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSheetTypeIcon(SheetType type, ColorScheme colorScheme) {
    IconData icon;
    Color color;

    switch (type) {
      case SheetType.incomingCall:
        icon = Icons.phone_callback_rounded;
        color = Colors.blue;
        break;
      case SheetType.outgoingNegative:
        icon = Icons.phone_missed_rounded;
        color = Colors.red;
        break;
      case SheetType.outgoingPositive:
        icon = Icons.phone_forwarded_rounded;
        color = Colors.green;
        break;
      case SheetType.successfulVisit:
        icon = Icons.check_circle_rounded;
        color = Colors.teal;
        break;
      case SheetType.unsuccessfulVisit:
        icon = Icons.cancel_rounded;
        color = Colors.orange;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildInfoRow(
    ThemeData theme,
    ColorScheme colorScheme, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: theme.textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
