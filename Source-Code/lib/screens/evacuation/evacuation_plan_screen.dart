import 'package:flutter/material.dart';

import '../../models/evacuation_plan.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/section_card.dart';
import 'evacuation_step_dialog.dart';
import 'go_bag_checklist_widget.dart';

/// Switchable Home and Workplace evacuation planner synced with MongoDB.
class EvacuationPlanScreen extends StatefulWidget {
  const EvacuationPlanScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<EvacuationPlanScreen> createState() => _EvacuationPlanScreenState();
}

class _EvacuationPlanScreenState extends State<EvacuationPlanScreen> {
  EvacuationLocationType _activeType = EvacuationLocationType.home;

  Future<void> _editPlan(EvacuationPlan? existing) async {
    final TextEditingController nameCtrl = TextEditingController(
      text: existing?.locationName ??
          (_activeType == EvacuationLocationType.home ? 'Home' : 'Workplace'),
    );
    final TextEditingController addrCtrl =
        TextEditingController(text: existing?.address ?? '');
    final TextEditingController primaryCtrl =
        TextEditingController(text: existing?.primaryExit ?? '');
    final TextEditingController backupCtrl =
        TextEditingController(text: existing?.secondaryExit ?? '');
    final TextEditingController assemblyCtrl =
        TextEditingController(text: existing?.assemblyPoint ?? '');
    final TextEditingController barrierCtrl =
        TextEditingController(text: existing?.accessibilityBarriers ?? '');
    final TextEditingController shutoffCtrl =
        TextEditingController(text: existing?.utilityShutoffNotes ?? '');
    final TextEditingController roleCtrl =
        TextEditingController(text: existing?.assistanceRoles ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _activeType == EvacuationLocationType.home
                      ? 'Edit Home Plan'
                      : 'Edit Workplace Plan',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Location Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addrCtrl,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: primaryCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Primary Accessible Exit'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: backupCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Alternative Exit'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: assemblyCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Safe Assembly Point'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: barrierCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Stair / Lift / Accessibility Barriers',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: shutoffCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Utility Shutoff Notes'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Assistance Roles / Buddies',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Plan & Mark Reviewed'),
                  onPressed: () async {
                    final EvacuationPlan plan = EvacuationPlan(
                      id: existing?.id ?? '',
                      locationType: _activeType,
                      locationName: nameCtrl.text.trim(),
                      address: addrCtrl.text.trim(),
                      primaryExit: primaryCtrl.text.trim(),
                      secondaryExit: backupCtrl.text.trim(),
                      assemblyPoint: assemblyCtrl.text.trim(),
                      accessibilityBarriers: barrierCtrl.text.trim(),
                      utilityShutoffNotes: shutoffCtrl.text.trim(),
                      assistanceRoles: roleCtrl.text.trim(),
                      steps: existing?.steps ?? const <EvacuationStep>[],
                      goBagItems: existing?.goBagItems ?? const <ChecklistItem>[],
                    );
                    final bool ok = await widget.controller.saveEvacuationPlan(
                      plan,
                      markReviewed: true,
                    );
                    if (ok && ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    nameCtrl.dispose();
    addrCtrl.dispose();
    primaryCtrl.dispose();
    backupCtrl.dispose();
    assemblyCtrl.dispose();
    barrierCtrl.dispose();
    shutoffCtrl.dispose();
    roleCtrl.dispose();
  }

  Future<void> _addStep() async {
    final EvacuationStepInput? input = await EvacuationStepDialog.show(context);
    if (input != null) {
      await widget.controller.addStep(_activeType, input.title, input.details);
    }
  }

  Future<void> _confirmDeletePlan() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete evacuation plan?',
        message: 'Remove the saved ${_activeType.name} evacuation plan?',
        confirmLabel: 'Delete',
      ),
    );
    if (yes == true) {
      await widget.controller.deleteEvacuationPlan(_activeType);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final EvacuationPlan? plan = widget.controller.state.planFor(_activeType);
        final List<EvacuationStep> steps = plan?.steps ?? const <EvacuationStep>[];
        final List<ChecklistItem> goBag =
            plan?.goBagItems ?? const <ChecklistItem>[];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Evacuation Plans'),
            actions: <Widget>[
              if (plan != null)
                IconButton(
                  tooltip: 'Delete plan',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _confirmDeletePlan,
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              SegmentedButton<EvacuationLocationType>(
                segments: const <ButtonSegment<EvacuationLocationType>>[
                  ButtonSegment<EvacuationLocationType>(
                    value: EvacuationLocationType.home,
                    icon: Icon(Icons.home_outlined),
                    label: Text('Home'),
                  ),
                  ButtonSegment<EvacuationLocationType>(
                    value: EvacuationLocationType.workplace,
                    icon: Icon(Icons.business_outlined),
                    label: Text('Workplace'),
                  ),
                ],
                selected: <EvacuationLocationType>{_activeType},
                onSelectionChanged: (Set<EvacuationLocationType> selection) {
                  setState(() => _activeType = selection.first);
                },
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: plan?.locationName.isNotEmpty == true
                    ? plan!.locationName
                    : (_activeType == EvacuationLocationType.home
                        ? 'Home Plan'
                        : 'Workplace Plan'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (plan == null)
                      const Text(
                        'No plan saved yet for this location. Tap Edit Plan to add exits and meeting points.',
                      )
                    else ...<Widget>[
                      _row('Address', plan.address),
                      _row('Primary Exit', plan.primaryExit),
                      _row('Alternative Exit', plan.secondaryExit),
                      _row('Assembly Point', plan.assemblyPoint),
                      _row('Accessibility Barriers', plan.accessibilityBarriers),
                      _row('Utility Shutoffs', plan.utilityShutoffNotes),
                      _row('Assistance Roles', plan.assistanceRoles),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(plan == null ? 'Create Plan' : 'Edit Plan'),
                      onPressed: () => _editPlan(plan),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Evacuation Steps (${steps.length})',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (steps.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No steps yet. Add clear step-by-step instructions.'),
                      )
                    else
                      ...steps.map(
                        (EvacuationStep s) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: s.isCompleted,
                          title: Text('${s.order + 1}. ${s.title}'),
                          subtitle: s.details.isNotEmpty ? Text(s.details) : null,
                          secondary: IconButton(
                            tooltip: 'Delete step',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                widget.controller.deleteStep(_activeType, s.id),
                          ),
                          onChanged: (_) =>
                              widget.controller.toggleStep(_activeType, s),
                        ),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Add Step'),
                      onPressed: _addStep,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Go-Bag Checklist (${goBag.where((ChecklistItem i) => i.isPacked).length}/${goBag.length})',
                child: GoBagChecklistWidget(
                  controller: widget.controller,
                  locationType: _activeType,
                  items: goBag,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text('$label: $value'),
    );
  }
}
