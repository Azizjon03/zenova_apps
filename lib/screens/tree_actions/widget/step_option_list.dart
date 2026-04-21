import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../helper/colors.dart';
import '../data/tree_actions_data.dart';
import '../model/tree_action_model.dart';

/// Step Option List Widget
/// Universal widget for displaying option lists in wizard steps
class StepOptionList extends StatelessWidget {
  final List<TreeActionItem> items;
  final String? selectedId;
  final void Function(TreeActionItem)? onSelect;
  final void Function(SimpleStatusItem)? onSelectSimple;
  final bool isSimpleList;

  // For address selection
  final bool isAddressSelection;
  final void Function(String id, String name)? onSelectAddress;

  // For notification selection
  final bool isNotificationSelection;
  final void Function(String id, String name)? onSelectNotification;

  const StepOptionList({
    super.key,
    required this.items,
    this.selectedId,
    this.onSelect,
    this.onSelectSimple,
    this.isSimpleList = false,
    this.isAddressSelection = false,
    this.onSelectAddress,
    this.isNotificationSelection = false,
    this.onSelectNotification,
  });

  /// Factory for address selection
  factory StepOptionList.forAddress({
    Key? key,
    String? selectedId,
    required void Function(String id, String name) onSelectAddress,
  }) {
    return StepOptionList(
      key: key,
      items: const [],
      selectedId: selectedId,
      isAddressSelection: true,
      onSelectAddress: onSelectAddress,
    );
  }

  /// Factory for notification selection
  factory StepOptionList.forNotification({
    Key? key,
    String? selectedId,
    required void Function(String id, String name) onSelectNotification,
  }) {
    return StepOptionList(
      key: key,
      items: const [],
      selectedId: selectedId,
      isNotificationSelection: true,
      onSelectNotification: onSelectNotification,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isAddressSelection) {
      return _buildAddressOptions();
    }

    if (isNotificationSelection) {
      return _buildNotificationOptions();
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'no_options_available'.tr(),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = selectedId == item.id;

        return _OptionCard(
          title: item.name.tr(),
          note: item.note,
          isSelected: isSelected,
          onTap: () {
            if (isSimpleList && onSelectSimple != null) {
              onSelectSimple!(SimpleStatusItem(
                id: item.id,
                name: item.name,
              ));
            } else if (onSelect != null) {
              onSelect!(item);
            }
          },
        );
      },
    );
  }

  Widget _buildAddressOptions() {
    final options = TreeActionsData.successfulVisitConfig['addressOptions']
        as List<Map<String, dynamic>>;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = selectedId == option['id'];
        final translatedName = _getAddressTranslation(option['id'] as String);

        return _OptionCard(
          title: translatedName,
          isSelected: isSelected,
          icon: _getAddressIcon(option['id'] as String),
          onTap: () {
            if (onSelectAddress != null) {
              onSelectAddress!(
                option['id'] as String,
                translatedName, // Use translated name
              );
            }
          },
        );
      },
    );
  }

  Widget _buildNotificationOptions() {
    final options = TreeActionsData.successfulVisitConfig['notificationTypes']
        as List<Map<String, dynamic>>;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = selectedId == option['id'];
        final translatedName = _getNotificationTranslation(option['id'] as String);

        return _OptionCard(
          title: translatedName,
          isSelected: isSelected,
          icon: _getNotificationIcon(option['id'] as String),
          onTap: () {
            if (onSelectNotification != null) {
              onSelectNotification!(
                option['id'] as String,
                translatedName, // Use translated name
              );
            }
          },
        );
      },
    );
  }

  String _getAddressTranslation(String id) {
    switch (id) {
      case 'addr_reg':
        return 'addr_registration'.tr();
      case 'addr_live':
        return 'addr_residence'.tr();
      case 'addr_work':
        return 'addr_work'.tr();
      default:
        return id;
    }
  }

  IconData _getAddressIcon(String id) {
    switch (id) {
      case 'addr_reg':
        return Icons.home;
      case 'addr_live':
        return Icons.location_on;
      case 'addr_work':
        return Icons.work;
      default:
        return Icons.place;
    }
  }

  String _getNotificationTranslation(String id) {
    switch (id) {
      case 'notif_personal':
        return 'notif_personal'.tr();
      case 'notif_refused':
        return 'notif_refused'.tr();
      case 'notif_left':
        return 'notif_left'.tr();
      default:
        return id;
    }
  }

  IconData _getNotificationIcon(String id) {
    switch (id) {
      case 'notif_personal':
        return Icons.person;
      case 'notif_refused':
        return Icons.block;
      case 'notif_left':
        return Icons.markunread_mailbox;
      default:
        return Icons.notifications;
    }
  }
}

class _OptionCard extends StatelessWidget {
  final String title;
  final String? note;
  final bool isSelected;
  final IconData? icon;
  final VoidCallback onTap;

  const _OptionCard({
    required this.title,
    this.note,
    required this.isSelected,
    this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: isSelected ? 3 : 1,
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
              // Radio indicator or icon
              if (icon != null)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryColor.withValues(alpha: 0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color:
                        isSelected ? AppColors.primaryColor : Colors.grey.shade600,
                    size: 20,
                  ),
                )
              else
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryColor
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                    color: isSelected
                        ? AppColors.primaryColor
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
              const SizedBox(width: 12),
              // Title and note
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color:
                            isSelected ? AppColors.primaryColor : Colors.black87,
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          note!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Selected indicator
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryColor,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
