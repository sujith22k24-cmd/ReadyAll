import 'package:flutter/material.dart';

import '../../models/emergency_profile.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_badge.dart';
import 'communication_section_sheet.dart';
import 'info_card_preview_screen.dart';
import 'medical_section_sheet.dart';
import 'mobility_section_sheet.dart';

/// Emergency information card editor covering profile, mobility, medical, and communication.
class InfoCardScreen extends StatelessWidget {
  const InfoCardScreen({super.key, required this.controller});

  final ReadyAllController controller;

  Future<void> _openProfileSheet(BuildContext context) async {
    final EmergencyProfile p = controller.state.profile;
    final TextEditingController nameCtrl =
        TextEditingController(text: p.fullName.isNotEmpty ? p.fullName : (controller.currentUser?.fullName ?? ''));
    final TextEditingController langCtrl =
        TextEditingController(text: p.preferredLanguage);
    final TextEditingController bloodCtrl =
        TextEditingController(text: p.bloodType);
    final TextEditingController alertCtrl =
        TextEditingController(text: p.criticalAlert);
    final TextEditingController notesCtrl = TextEditingController(text: p.notes);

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
                  'Identity & Critical Alert',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: langCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Preferred Language'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bloodCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Blood Group (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: alertCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Critical Alert Banner',
                    hintText: 'e.g. Uses wheelchair, cannot use stairs',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Identity Info'),
                  onPressed: () async {
                    final bool ok = await controller.saveEmergencyCard(
                      profile: p.copyWith(
                        fullName: nameCtrl.text,
                        preferredLanguage: langCtrl.text,
                        bloodType: bloodCtrl.text,
                        criticalAlert: alertCtrl.text,
                        notes: notesCtrl.text,
                      ),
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
    langCtrl.dispose();
    bloodCtrl.dispose();
    alertCtrl.dispose();
    notesCtrl.dispose();
  }

  void _openSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => sheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final readiness = controller.readiness;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Emergency Info Card'),
            actions: <Widget>[
              IconButton(
                tooltip: 'High-contrast responder card',
                icon: const Icon(Icons.visibility_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          InfoCardPreviewScreen(controller: controller),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              FilledButton.icon(
                icon: const Icon(Icons.medical_information_outlined),
                label: const Text('Open High-Contrast Responder Card'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          InfoCardPreviewScreen(controller: controller),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Identity & Alert',
                trailing: StatusBadge(
                  label: readiness.profileDone ? 'Ready' : 'Empty',
                  isComplete: readiness.profileDone,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller.state.profile.criticalAlert.isNotEmpty
                          ? controller.state.profile.criticalAlert
                          : 'Add your name, blood group, and critical alert banner.',
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Identity'),
                      onPressed: () => _openProfileSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Mobility Needs',
                trailing: StatusBadge(
                  label: readiness.mobilityDone ? 'Ready' : 'Empty',
                  isComplete: readiness.mobilityDone,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller.state.mobilityNeeds.mobilityAids.isNotEmpty
                          ? controller.state.mobilityNeeds.mobilityAids
                          : 'Document mobility aids, stair limits, and transfer help.',
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.accessible_outlined),
                      label: const Text('Edit Mobility'),
                      onPressed: () => _openSheet(
                        context,
                        MobilitySectionSheet(controller: controller),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Medical Info & Allergies',
                trailing: StatusBadge(
                  label: readiness.medicalDone ? 'Ready' : 'Empty',
                  isComplete: readiness.medicalDone,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller.state.medicalNeeds.allergies.isNotEmpty
                          ? 'Allergies: ${controller.state.medicalNeeds.allergies}'
                          : 'Optional user-provided medical info. Private by default.',
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.local_hospital_outlined),
                      label: const Text('Edit Medical Info'),
                      onPressed: () => _openSheet(
                        context,
                        MedicalSectionSheet(controller: controller),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Communication Needs',
                trailing: StatusBadge(
                  label: readiness.communicationDone ? 'Ready' : 'Empty',
                  isComplete: readiness.communicationDone,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      controller
                              .state.communicationNeeds.preferredMethods.isNotEmpty
                          ? controller.state.communicationNeeds.preferredMethods
                          : 'Add preferred communication methods and key phrases.',
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('Edit Communication'),
                      onPressed: () => _openSheet(
                        context,
                        CommunicationSectionSheet(controller: controller),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
