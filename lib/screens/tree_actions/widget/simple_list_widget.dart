import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../model/tree_action_model.dart';

/// Simple List Widget
/// Displays a flat list of items (no hierarchy)
/// Used for Sheet 2 (Outgoing Negative)
class SimpleListWidget extends StatelessWidget {
  const SimpleListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) return const SizedBox.shrink();

        // Convert TreeActionItems to SimpleStatusItems
        final items = state.level1Items.map((item) {
          return SimpleStatusItem(id: item.id, name: item.name);
        }).toList();

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = state.selectedSimpleStatus?.id == item.id;

            return _SimpleListTile(
              item: item,
              isSelected: isSelected,
              onTap: () {
                context
                    .read<TreeActionsBloc>()
                    .add(TreeActionsSelectSimpleStatus(item));
              },
            );
          },
        );
      },
    );
  }
}

class _SimpleListTile extends StatelessWidget {
  final SimpleStatusItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _SimpleListTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio-like indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? AppColors.primaryColor : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 16),

            // Item name
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? AppColors.primaryColor : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
