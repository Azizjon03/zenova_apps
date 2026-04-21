import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../model/tree_action_model.dart';

/// Tree View Widget
/// Displays hierarchical tree with vertical expand/collapse
/// Used for Sheets 1, 3, 4, 5
class TreeViewWidget extends StatelessWidget {
  const TreeViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) return const SizedBox.shrink();

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: state.level1Items.length,
          itemBuilder: (context, index) {
            final item = state.level1Items[index];
            final isExpanded = state.selectedLevel1?.id == item.id;

            return _ExpandableTreeItem(
              item: item,
              level: 1,
              isExpanded: isExpanded,
              isSelected: isExpanded,
              selectedLevel2: state.selectedLevel2,
              selectedLevel3: state.selectedLevel3,
              onTap: () {
                if (isExpanded) {
                  // Collapse - clear selection
                  context.read<TreeActionsBloc>().add(TreeActionsClearSelection());
                } else {
                  // Expand
                  context.read<TreeActionsBloc>().add(TreeActionsSelectLevel1(item));
                }
              },
            );
          },
        );
      },
    );
  }
}

/// Expandable Tree Item with nested children
class _ExpandableTreeItem extends StatelessWidget {
  final TreeActionItem item;
  final int level;
  final bool isExpanded;
  final bool isSelected;
  final TreeActionItem? selectedLevel2;
  final TreeActionItem? selectedLevel3;
  final VoidCallback onTap;

  const _ExpandableTreeItem({
    required this.item,
    required this.level,
    required this.isExpanded,
    required this.isSelected,
    this.selectedLevel2,
    this.selectedLevel3,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasChildren = item.hasChildren;
    final leftPadding = 16.0 * level;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Item tile
        InkWell(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.only(
              left: leftPadding,
              right: 16,
              top: 14,
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? _getLevelColor(level).withValues(alpha: 0.1)
                  : Colors.transparent,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
                left: isSelected
                    ? BorderSide(color: _getLevelColor(level), width: 3)
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                // Expand/collapse icon
                if (hasChildren)
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: _getLevelColor(level),
                    ),
                  )
                else
                  const SizedBox(width: 20),

                const SizedBox(width: 8),

                // Level indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getLevelColor(level).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'level_1'.tr(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _getLevelColor(level),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Item name
                Expanded(
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? _getLevelColor(level) : Colors.black87,
                    ),
                  ),
                ),

                // Note badge
                if (item.note != null)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.note!,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),

                // Selection check
                if (isSelected && !hasChildren)
                  Icon(
                    Icons.check_circle,
                    size: 20,
                    color: Colors.green,
                  ),
              ],
            ),
          ),
        ),

        // Children (Level 2)
        if (isExpanded && item.children != null)
          ...item.children!.map((child) {
            final isChildExpanded = selectedLevel2?.id == child.id;
            final isChildSelected = isChildExpanded;

            return _Level2Item(
              item: child,
              isExpanded: isChildExpanded,
              isSelected: isChildSelected,
              selectedLevel3: selectedLevel3,
            );
          }),
      ],
    );
  }

  Color _getLevelColor(int level) {
    switch (level) {
      case 1:
        return AppColors.primaryColor;
      case 2:
        return Colors.teal;
      case 3:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

/// Level 2 Item
class _Level2Item extends StatelessWidget {
  final TreeActionItem item;
  final bool isExpanded;
  final bool isSelected;
  final TreeActionItem? selectedLevel3;

  const _Level2Item({
    required this.item,
    required this.isExpanded,
    required this.isSelected,
    this.selectedLevel3,
  });

  @override
  Widget build(BuildContext context) {
    final hasChildren = item.hasChildren;
    const leftPadding = 16.0 * 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Item tile
        InkWell(
          onTap: () {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel2(item));
          },
          child: Container(
            padding: const EdgeInsets.only(
              left: leftPadding,
              right: 16,
              top: 12,
              bottom: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.teal.withValues(alpha: 0.1)
                  : Colors.grey.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
                left: isSelected
                    ? const BorderSide(color: Colors.teal, width: 3)
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                // Expand/collapse icon
                if (hasChildren)
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: Colors.teal,
                    ),
                  )
                else
                  const SizedBox(width: 18),

                const SizedBox(width: 8),

                // Level indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'level_2'.tr(),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Item name
                Expanded(
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.teal : Colors.black87,
                    ),
                  ),
                ),

                // Note badge
                if (item.note != null)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.note!,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),

                // Selection check
                if (isSelected && !hasChildren)
                  const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: Colors.green,
                  ),
              ],
            ),
          ),
        ),

        // Children (Level 3)
        if (isExpanded && item.children != null)
          ...item.children!.map((child) {
            final isChildSelected = selectedLevel3?.id == child.id;

            return _Level3Item(
              item: child,
              isSelected: isChildSelected,
            );
          }),
      ],
    );
  }
}

/// Level 3 Item (leaf)
class _Level3Item extends StatelessWidget {
  final TreeActionItem item;
  final bool isSelected;

  const _Level3Item({
    required this.item,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    const leftPadding = 16.0 * 3;

    return InkWell(
      onTap: () {
        context.read<TreeActionsBloc>().add(TreeActionsSelectLevel3(item));
      },
      child: Container(
        padding: const EdgeInsets.only(
          left: leftPadding,
          right: 16,
          top: 10,
          bottom: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.purple.withValues(alpha: 0.1)
              : Colors.grey.shade100,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200),
            left: isSelected
                ? const BorderSide(color: Colors.purple, width: 3)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 18), // Align with parent icons

            const SizedBox(width: 8),

            // Level indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'level_3'.tr(),
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Item name
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.purple : Colors.black87,
                ),
              ),
            ),

            // Note badge
            if (item.note != null)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  item.note!,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),

            // Selection check
            if (isSelected)
              const Icon(
                Icons.check_circle,
                size: 18,
                color: Colors.green,
              ),
          ],
        ),
      ),
    );
  }
}
