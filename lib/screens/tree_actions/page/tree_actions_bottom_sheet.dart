import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../services/tree_actions_sync_service.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../widget/wizard_stepper.dart';

/// Tree Actions Bottom Sheet
/// Main entry point for the Tree Actions feature with wizard stepper
class TreeActionsBottomSheet extends StatelessWidget {
  final int clientId;
  final int? contractId;
  final String? contractNumber;
  final int companyId;

  const TreeActionsBottomSheet({
    super.key,
    required this.clientId,
    this.contractId,
    this.contractNumber,
    required this.companyId,
  });

  /// Show the bottom sheet
  static Future<void> show(
    BuildContext context, {
    required int clientId,
    int? contractId,
    String? contractNumber,
    required int companyId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // Prevent dismiss by tapping outside
      enableDrag: false, // Prevent dismiss by dragging down
      backgroundColor: Colors.transparent,
      builder: (context) => TreeActionsBottomSheet(
        clientId: clientId,
        contractId: contractId,
        contractNumber: contractNumber,
        companyId: companyId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TreeActionsBloc()
        ..add(TreeActionsInitialize(
          clientId: clientId,
          contractId: contractId,
          contractNumber: contractNumber,
          companyId: companyId,
        )),
      child: const _TreeActionsContent(),
    );
  }
}

class _TreeActionsContent extends StatelessWidget {
  const _TreeActionsContent();

  Future<void> _showCloseConfirmation(BuildContext context) async {
    final shouldClose = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('close_confirmation_title'.tr()),
        content: Text('close_confirmation_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'confirm'.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldClose == true && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _showCloseConfirmation(context);
      },
      child: BlocListener<TreeActionsBloc, TreeActionsState>(
        listener: (context, state) {
          if (state is TreeActionsSuccess) {
            if (state.savedLocally) {
              // Show alert dialog for local save
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => AlertDialog(
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 48,
                  ),
                  title: Text(
                    'tree_action_saved_locally_title'.tr(),
                    textAlign: TextAlign.center,
                  ),
                  content: Text(
                    'tree_action_saved_locally_message'.tr(),
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        Navigator.of(context).pop();
                      },
                      child: Text('ok'.tr()),
                    ),
                  ],
                ),
              );
              // Start sync service to send later when internet is available
              TreeActionsSyncService().start(context);
            } else {
              // API success - show snackbar and close
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('tree_action_saved'.tr()),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.of(context).pop();
            }
          }
          if (state is TreeActionsFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error.tr()),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                // Drag handle
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Title with close button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'tree_actions_title'.tr(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _showCloseConfirmation(context),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Wizard Stepper content
                Expanded(
                  child: BlocBuilder<TreeActionsBloc, TreeActionsState>(
                    builder: (context, state) {
                      if (state is TreeActionsLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is TreeActionsSubmitting) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Saving...'),
                            ],
                          ),
                        );
                      }

                      if (state is TreeActionsReady) {
                        return const WizardStepper();
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }
}
