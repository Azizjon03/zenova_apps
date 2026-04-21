import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../data/tree_actions_data.dart';
import 'tree_view_widget.dart';

/// Visit Form Widget
/// Hybrid form for Sheet 4 (Successful Visit)
/// Contains: Address selection + Notification type + Tree selection
class VisitFormWidget extends StatelessWidget {
  const VisitFormWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) return const SizedBox.shrink();

        final config = TreeActionsData.successfulVisitConfig;
        final addressOptions =
            config['addressOptions'] as List<Map<String, dynamic>>;
        final notificationTypes =
            config['notificationTypes'] as List<Map<String, dynamic>>;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address Selection Section
              _SectionHeader(
                icon: Icons.location_on,
                title: 'select_address'.tr(),
              ),
              const SizedBox(height: 8),
              _OptionsList(
                options: addressOptions,
                selectedId: state.visitDetails?.selectedAddressId,
                onSelect: (id, name) {
                  context.read<TreeActionsBloc>().add(
                        TreeActionsUpdateVisitAddress(
                          addressId: id,
                          addressName: name,
                        ),
                      );
                },
              ),

              const SizedBox(height: 24),

              // Notification Type Section
              _SectionHeader(
                icon: Icons.notifications,
                title: 'notification_type'.tr(),
              ),
              const SizedBox(height: 8),
              _OptionsList(
                options: notificationTypes,
                selectedId: state.visitDetails?.notificationTypeId,
                onSelect: (id, name) {
                  context.read<TreeActionsBloc>().add(
                        TreeActionsUpdateNotificationType(
                          notificationId: id,
                          notificationName: name,
                        ),
                      );
                },
              ),

              const SizedBox(height: 24),

              // Divider
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'contact_result'.tr(),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 16),

              // Tree View Section (optional)
              SizedBox(
                height: 300,
                child: const TreeViewWidget(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _OptionsList extends StatelessWidget {
  final List<Map<String, dynamic>> options;
  final String? selectedId;
  final Function(String id, String name) onSelect;

  const _OptionsList({
    required this.options,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((option) {
        final id = option['id'] as String;
        final name = option['name'] as String;
        final isSelected = selectedId == id;

        return _OptionTile(
          name: name,
          isSelected: isSelected,
          onTap: () => onSelect(id, name),
        );
      }).toList(),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primaryColor.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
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
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14,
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
