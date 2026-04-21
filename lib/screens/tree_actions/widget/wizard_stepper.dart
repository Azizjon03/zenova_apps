import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/colors.dart';
import '../bloc/tree_actions_bloc.dart';
import '../bloc/tree_actions_event.dart';
import '../bloc/tree_actions_state.dart';
import '../model/tree_action_selection.dart';
import 'step_confirmation.dart';
import 'step_option_list.dart';
import 'step_type_selection.dart';

/// Wizard Stepper Widget
/// Main stepper wrapper with dynamic step generation
class WizardStepper extends StatefulWidget {
  const WizardStepper({super.key});

  @override
  State<WizardStepper> createState() => _WizardStepperState();
}

class _WizardStepperState extends State<WizardStepper> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreeActionsBloc, TreeActionsState>(
      builder: (context, state) {
        if (state is! TreeActionsReady) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(state),
            const SizedBox(height: 16),
            // Step content with slide animation
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  final slideAnimation = Tween<Offset>(
                    begin: const Offset(1.0, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOut,
                  ));
                  return SlideTransition(
                    position: slideAnimation,
                    child: child,
                  );
                },
                child: _buildStepContent(state),
              ),
            ),
            // Navigation buttons
            _buildNavigationButtons(state),
          ],
        );
      },
    );
  }

  Widget _buildProgressIndicator(TreeActionsReady state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getStepTitle(state),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${state.currentStep + 1}/${state.totalSteps}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (state.currentStep + 1) / state.totalSteps,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle(TreeActionsReady state) {
    if (state.selectedSheetType == null) {
      return 'tree_action_select_type'.tr();
    }

    switch (state.selectedSheetType!) {
      case SheetType.incomingCall:
      case SheetType.outgoingPositive:
        switch (state.currentStep) {
          case 0:
            return 'tree_action_select_type'.tr();
          case 1:
            return 'tree_action_level1'.tr();
          case 2:
            // If Level1 is leaf, this is confirm step
            if (state.selectedLevel1?.isLeaf == true) {
              return 'tree_action_confirm'.tr();
            }
            return 'tree_action_level2'.tr();
          case 3:
            // If Level2 is leaf, this is confirm step
            if (state.selectedLevel2?.isLeaf == true) {
              return 'tree_action_confirm'.tr();
            }
            return 'tree_action_level3'.tr();
          case 4:
            return 'tree_action_confirm'.tr();
          default:
            return '';
        }
      case SheetType.outgoingNegative:
        switch (state.currentStep) {
          case 0:
            return 'tree_action_select_type'.tr();
          case 1:
            return 'tree_action_reason'.tr();
          case 2:
            return 'tree_action_confirm'.tr();
          default:
            return '';
        }
      case SheetType.successfulVisit:
        switch (state.currentStep) {
          case 0:
            return 'tree_action_select_type'.tr();
          case 1:
            return 'tree_action_address'.tr();
          case 2:
            return 'tree_action_notification'.tr();
          case 3:
            return 'tree_action_level1'.tr();
          case 4:
            // If Level1 is leaf, this is confirm step
            if (state.selectedLevel1?.isLeaf == true) {
              return 'tree_action_confirm'.tr();
            }
            return 'tree_action_level2'.tr();
          case 5:
            // If Level2 is leaf, this is confirm step
            if (state.selectedLevel2?.isLeaf == true) {
              return 'tree_action_confirm'.tr();
            }
            return 'tree_action_level3'.tr();
          case 6:
            return 'tree_action_confirm'.tr();
          default:
            return '';
        }
      case SheetType.unsuccessfulVisit:
        switch (state.currentStep) {
          case 0:
            return 'tree_action_select_type'.tr();
          case 1:
            return 'tree_action_reason'.tr();
          case 2:
            return 'tree_action_confirm'.tr();
          default:
            return '';
        }
    }
  }

  Widget _buildStepContent(TreeActionsReady state) {
    // Step 0 - Type selection for all sheet types
    if (state.selectedSheetType == null || state.currentStep == 0) {
      return StepTypeSelection(key: const ValueKey('step_type'));
    }

    switch (state.selectedSheetType!) {
      case SheetType.incomingCall:
      case SheetType.outgoingPositive:
        return _buildTreeStepContent(state);
      case SheetType.outgoingNegative:
        return _buildSimpleStepContent(state);
      case SheetType.successfulVisit:
        return _buildVisitStepContent(state);
      case SheetType.unsuccessfulVisit:
        return _buildUnsuccessfulStepContent(state);
    }
  }

  Widget _buildTreeStepContent(TreeActionsReady state) {
    switch (state.currentStep) {
      case 1:
        return StepOptionList(
          key: const ValueKey('step_level1'),
          items: state.level1Items,
          selectedId: state.selectedLevel1?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel1(item));
          },
        );
      case 2:
        // If Level1 is leaf, show confirm
        if (state.selectedLevel1?.isLeaf == true) {
          return const StepConfirmation(key: ValueKey('step_confirm'));
        }
        return StepOptionList(
          key: const ValueKey('step_level2'),
          items: state.level2Items ?? [],
          selectedId: state.selectedLevel2?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel2(item));
          },
        );
      case 3:
        // If Level2 is leaf, show confirm
        if (state.selectedLevel2?.isLeaf == true) {
          return const StepConfirmation(key: ValueKey('step_confirm'));
        }
        return StepOptionList(
          key: const ValueKey('step_level3'),
          items: state.level3Items ?? [],
          selectedId: state.selectedLevel3?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel3(item));
          },
        );
      case 4:
        return const StepConfirmation(key: ValueKey('step_confirm'));
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSimpleStepContent(TreeActionsReady state) {
    switch (state.currentStep) {
      case 1:
        return StepOptionList(
          key: const ValueKey('step_simple'),
          items: state.level1Items,
          selectedId: state.selectedSimpleStatus?.id,
          onSelectSimple: (item) {
            context.read<TreeActionsBloc>().add(
                  TreeActionsSelectSimpleStatus(item),
                );
          },
          isSimpleList: true,
        );
      case 2:
        return const StepConfirmation(key: ValueKey('step_confirm'));
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildVisitStepContent(TreeActionsReady state) {
    switch (state.currentStep) {
      case 1:
        return StepOptionList.forAddress(
          key: const ValueKey('step_address'),
          selectedId: state.visitDetails?.selectedAddressId,
          onSelectAddress: (id, name) {
            context.read<TreeActionsBloc>().add(
                  TreeActionsUpdateVisitAddress(
                    addressId: id,
                    addressName: name,
                  ),
                );
          },
        );
      case 2:
        return StepOptionList.forNotification(
          key: const ValueKey('step_notification'),
          selectedId: state.visitDetails?.notificationTypeId,
          onSelectNotification: (id, name) {
            context.read<TreeActionsBloc>().add(
                  TreeActionsUpdateNotificationType(
                    notificationId: id,
                    notificationName: name,
                  ),
                );
          },
        );
      case 3:
        return StepOptionList(
          key: const ValueKey('step_level1'),
          items: state.level1Items,
          selectedId: state.selectedLevel1?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel1(item));
          },
        );
      case 4:
        // If Level1 is leaf, show confirm
        if (state.selectedLevel1?.isLeaf == true) {
          return const StepConfirmation(key: ValueKey('step_confirm'));
        }
        return StepOptionList(
          key: const ValueKey('step_level2'),
          items: state.level2Items ?? [],
          selectedId: state.selectedLevel2?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel2(item));
          },
        );
      case 5:
        // If Level2 is leaf, show confirm
        if (state.selectedLevel2?.isLeaf == true) {
          return const StepConfirmation(key: ValueKey('step_confirm'));
        }
        return StepOptionList(
          key: const ValueKey('step_level3'),
          items: state.level3Items ?? [],
          selectedId: state.selectedLevel3?.id,
          onSelect: (item) {
            context.read<TreeActionsBloc>().add(TreeActionsSelectLevel3(item));
          },
        );
      case 6:
        return const StepConfirmation(key: ValueKey('step_confirm'));
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildUnsuccessfulStepContent(TreeActionsReady state) {
    switch (state.currentStep) {
      case 1:
        return StepOptionList(
          key: const ValueKey('step_simple'),
          items: state.level1Items,
          selectedId: state.selectedSimpleStatus?.id,
          onSelectSimple: (item) {
            context.read<TreeActionsBloc>().add(
                  TreeActionsSelectSimpleStatus(item),
                );
          },
          isSimpleList: true,
        );
      case 2:
        return const StepConfirmation(key: ValueKey('step_confirm'));
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNavigationButtons(TreeActionsReady state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Back button
            if (!state.isFirstStep)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<TreeActionsBloc>().add(
                          TreeActionsPreviousStep(),
                        );
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: Text('back'.tr()),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
              ),
            if (!state.isFirstStep) const SizedBox(width: 12),
            // Next/Submit button
            Expanded(
              flex: state.isFirstStep ? 1 : 1,
              child: ElevatedButton.icon(
                onPressed: state.canContinue
                    ? () {
                        if (state.isLastStep) {
                          context.read<TreeActionsBloc>().add(
                                TreeActionsSubmit(),
                              );
                        } else {
                          context.read<TreeActionsBloc>().add(
                                TreeActionsNextStep(),
                              );
                        }
                      }
                    : null,
                icon: Icon(state.isLastStep ? Icons.check : Icons.arrow_forward),
                label: Text(state.isLastStep ? 'save'.tr() : 'next'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
