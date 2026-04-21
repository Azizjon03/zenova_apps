import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../model/tree_action_selection.dart';

/// Step Type Selection Widget
/// Allows user to select the sheet type (Step 0)
class StepTypeSelection extends StatelessWidget {
  const StepTypeSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) {
          return const SizedBox.shrink();
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            _TypeCard(
              type: SheetType.incomingCall,
              icon: Icons.phone_callback,
              isSelected: state.selectedSheetType == SheetType.incomingCall,
              onTap: () => _selectType(context, SheetType.incomingCall),
            ),
            _TypeCard(
              type: SheetType.outgoingNegative,
              icon: Icons.phone_missed,
              isSelected: state.selectedSheetType == SheetType.outgoingNegative,
              onTap: () => _selectType(context, SheetType.outgoingNegative),
            ),
            _TypeCard(
              type: SheetType.outgoingPositive,
              icon: Icons.phone_forwarded,
              isSelected: state.selectedSheetType == SheetType.outgoingPositive,
              onTap: () => _selectType(context, SheetType.outgoingPositive),
            ),
            _TypeCard(
              type: SheetType.successfulVisit,
              icon: Icons.check_circle,
              isSelected: state.selectedSheetType == SheetType.successfulVisit,
              onTap: () => _selectType(context, SheetType.successfulVisit),
            ),
            _TypeCard(
              type: SheetType.unsuccessfulVisit,
              icon: Icons.cancel,
              isSelected: state.selectedSheetType == SheetType.unsuccessfulVisit,
              onTap: () => _selectType(context, SheetType.unsuccessfulVisit),
            ),
          ],
        );
      },
    );
  }

  void _selectType(BuildContext context, SheetType type) {
    context.read<TreeActionsBloc>().add(TreeActionsSelectSheetType(type));
  }
}

class _TypeCard extends StatelessWidget {
  final SheetType type;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.type,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryColor
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTypeName(type),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primaryColor
                            : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getTypeDescription(type),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryColor,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeName(SheetType type) {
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

  String _getTypeDescription(SheetType type) {
    switch (type) {
      case SheetType.incomingCall:
        return 'tree_action_incoming_call_desc'.tr();
      case SheetType.outgoingNegative:
        return 'tree_action_outgoing_negative_desc'.tr();
      case SheetType.outgoingPositive:
        return 'tree_action_outgoing_positive_desc'.tr();
      case SheetType.successfulVisit:
        return 'tree_action_successful_visit_desc'.tr();
      case SheetType.unsuccessfulVisit:
        return 'tree_action_unsuccessful_visit_desc'.tr();
    }
  }
}
