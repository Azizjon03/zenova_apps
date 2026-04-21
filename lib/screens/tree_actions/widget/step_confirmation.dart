import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../model/tree_action_selection.dart';

/// Step Confirmation Widget
/// Final step showing selection summary and comment input
class StepConfirmation extends StatefulWidget {
  const StepConfirmation({super.key});

  @override
  State<StepConfirmation> createState() => _StepConfirmationState();
}

class _StepConfirmationState extends State<StepConfirmation> {
  final _commentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _phoneFormatter = MaskTextInputFormatter(
    mask: '(##) ### ## ##',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    final state = context.read<TreeActionsBloc>().state;
    if (state is TreeActionsReady) {
      if (state.comment != null) {
        _commentController.text = state.comment!;
      }
      // Initialize phone controller from existing data
      if (state.extraPhoneNumbers != null &&
          state.extraPhoneNumbers!.isNotEmpty) {
        _phoneController.text = state.extraPhoneNumbers!.first;
      }
    }
  }

  void _updatePhoneNumber() {
    final phone = _phoneController.text.trim();
    context.read<TreeActionsBloc>().add(
          TreeActionsUpdateExtraPhoneNumbers(
            phone.isEmpty ? null : [phone],
          ),
        );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) {
          return const SizedBox.shrink();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary card
              _buildSummaryCard(state),
              const SizedBox(height: 20),
              // Promise date picker (if promise status selected)
              if (_isPromiseStatusSelected(state)) ...[
                _buildPromiseDateSection(state),
                const SizedBox(height: 20),
              ],
              // Extra phone numbers (if extra_numbers status selected)
              if (_isExtraNumbersStatusSelected(state)) ...[
                _buildExtraPhoneNumbersSection(state),
                const SizedBox(height: 20),
              ],
              // Comment section
              _buildCommentSection(state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(TreeActionsReady state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'tree_action_summary'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            // Sheet type
            _buildSummaryRow(
              'tree_action_type'.tr(),
              _getSheetTypeName(state.selectedSheetType),
              Icons.category,
            ),
            // Visit details (for Sheet 4)
            if (state.selectedSheetType == SheetType.successfulVisit) ...[
              if (state.visitDetails?.selectedAddressName != null)
                _buildSummaryRow(
                  'tree_action_address'.tr(),
                  state.visitDetails!.selectedAddressName!,
                  Icons.location_on,
                ),
              if (state.visitDetails?.notificationTypeName != null)
                _buildSummaryRow(
                  'tree_action_notification'.tr(),
                  state.visitDetails!.notificationTypeName!,
                  Icons.notifications,
                ),
            ],
            // Level selections
            if (state.selectedLevel1 != null)
              _buildSummaryRow(
                'tree_action_level1'.tr(),
                state.selectedLevel1!.name.tr(),
                Icons.person,
              ),
            if (state.selectedLevel2 != null)
              _buildSummaryRow(
                'tree_action_level2'.tr(),
                state.selectedLevel2!.name.tr(),
                Icons.label,
              ),
            if (state.selectedLevel3 != null)
              _buildSummaryRow(
                'tree_action_level3'.tr(),
                state.selectedLevel3!.name.tr(),
                Icons.label_important,
              ),
            // Simple status (for Sheet 2 and 5)
            if (state.selectedSimpleStatus != null)
              _buildSummaryRow(
                'tree_action_reason'.tr(),
                state.selectedSimpleStatus!.name.tr(),
                Icons.info,
              ),
            // Note if exists
            if (_getNote(state) != null)
              _buildSummaryRow(
                'tree_action_note'.tr(),
                _getNote(state)!.tr(),
                Icons.note,
                isNote: true,
              ),
            // Promise date if selected
            if (_isPromiseStatusSelected(state) && state.promiseDate != null)
              _buildSummaryRow(
                'promise_date'.tr(),
                DateFormat('dd.MM.yyyy').format(state.promiseDate!),
                Icons.calendar_today,
              ),
            // Extra phone number (if provided)
            if (state.extraPhoneNumbers != null &&
                state.extraPhoneNumbers!.isNotEmpty)
              _buildSummaryRow(
                'extra_phone_number'.tr(),
                '+998 ${state.extraPhoneNumbers!.first}',
                Icons.phone,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    IconData icon, {
    bool isNote = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                if (isNote)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection(TreeActionsReady state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'tree_action_comment'.tr(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'tree_action_comment_hint'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primaryColor),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          onChanged: (value) {
            context.read<TreeActionsBloc>().add(
                  TreeActionsUpdateComment(value),
                );
          },
        ),
      ],
    );
  }

  String _getSheetTypeName(SheetType? type) {
    if (type == null) return '';
    switch (type) {
      case SheetType.incomingCall:
        return 'tree_action_incoming_call'.tr();
      case SheetType.outgoingNegative:
        return 'tree_action_outgoing_negative'.tr();
      case SheetType.outgoingPositive:
        return 'tree_action_outgoing_positive'.tr();
      case SheetType.successfulVisit:
        return 'tree_action_successful_visit'.tr();
      case SheetType.unsuccessfulVisit:
        return 'tree_action_unsuccessful_visit'.tr();
    }
  }

  String? _getNote(TreeActionsReady state) {
    return state.selectedLevel3?.note ??
        state.selectedLevel2?.note ??
        state.selectedLevel1?.note;
  }

  /// Check if promise status is selected
  bool _isPromiseStatusSelected(TreeActionsReady state) {
    final level2Id = state.selectedLevel2?.id;
    if (level2Id == null) return false;
    return level2Id.contains('promise');
  }

  /// Check if extra_numbers status is selected
  bool _isExtraNumbersStatusSelected(TreeActionsReady state) {
    final level2Id = state.selectedLevel2?.id;
    if (level2Id == null) return false;
    return level2Id.contains('extra_numbers');
  }

  /// Build promise date picker section
  Widget _buildPromiseDateSection(TreeActionsReady state) {
    final dateFormat = DateFormat('dd.MM.yyyy');

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: AppColors.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'promise_date'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _selectPromiseDate(context, state),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: state.promiseDate == null
                        ? Colors.red.shade300
                        : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade50,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.date_range,
                      color: state.promiseDate == null
                          ? Colors.red.shade400
                          : AppColors.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.promiseDate != null
                            ? dateFormat.format(state.promiseDate!)
                            : 'select_promise_date'.tr(),
                        style: TextStyle(
                          fontSize: 15,
                          color: state.promiseDate != null
                              ? Colors.black87
                              : Colors.grey.shade600,
                          fontWeight: state.promiseDate != null
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
            if (state.promiseDate == null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red.shade400,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'promise_date_required'.tr(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade400,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Show date picker dialog
  Future<void> _selectPromiseDate(
    BuildContext context,
    TreeActionsReady state,
  ) async {
    final now = DateTime.now();
    final initialDate = state.promiseDate ?? now;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && context.mounted) {
      // Set the time to current time
      final dateWithTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        now.hour,
        now.minute,
      );
      context.read<TreeActionsBloc>().add(
            TreeActionsUpdatePromiseDate(dateWithTime),
          );
    }
  }

  /// Build extra phone number input section
  Widget _buildExtraPhoneNumbersSection(TreeActionsReady state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.phone,
                  color: AppColors.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'extra_phone_number'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Single phone number field
            TextField(
              controller: _phoneController,
              inputFormatters: [_phoneFormatter],
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: '(99) 123 45 67',
                prefixIcon: const Icon(Icons.phone_android),
                prefixText: '+998 ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: (_) => _updatePhoneNumber(),
            ),
            const SizedBox(height: 8),
            // Hint text
            Text(
              'extra_phone_number_hint'.tr(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
