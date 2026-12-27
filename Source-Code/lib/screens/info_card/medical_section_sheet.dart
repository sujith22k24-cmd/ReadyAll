import 'package:flutter/material.dart';

import '../../models/emergency_profile.dart';
import '../../state/readyall_controller.dart';

/// Modal editor sheet for medical information and allergies.
class MedicalSectionSheet extends StatefulWidget {
  const MedicalSectionSheet({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<MedicalSectionSheet> createState() => _MedicalSectionSheetState();
}

class _MedicalSectionSheetState extends State<MedicalSectionSheet> {
  late final TextEditingController _conditions;
  late final TextEditingController _medications;
  late final TextEditingController _allergies;
  late final TextEditingController _devices;
  late final TextEditingController _physician;
  late final TextEditingController _hospital;
  late final TextEditingController _instructions;

  @override
  void initState() {
    super.initState();
    final MedicalNeeds m = widget.controller.state.medicalNeeds;
    _conditions = TextEditingController(text: m.conditions);
    _medications = TextEditingController(text: m.medications);
    _allergies = TextEditingController(text: m.allergies);
    _devices = TextEditingController(text: m.implantsOrDevices);
    _physician = TextEditingController(text: m.physicianContact);
    _hospital = TextEditingController(text: m.hospitalPreference);
    _instructions = TextEditingController(text: m.criticalInstructions);
  }

  @override
  void dispose() {
    _conditions.dispose();
    _medications.dispose();
    _allergies.dispose();
    _devices.dispose();
    _physician.dispose();
    _hospital.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bool ok = await widget.controller.saveEmergencyCard(
      medical: MedicalNeeds(
        conditions: _conditions.text,
        medications: _medications.text,
        allergies: _allergies.text,
        implantsOrDevices: _devices.text,
        physicianContact: _physician.text,
        hospitalPreference: _hospital.text,
        criticalInstructions: _instructions.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Medical Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'User-provided only. Shared strictly when you opt in per contact.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _conditions,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Medical conditions'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _allergies,
              decoration: const InputDecoration(labelText: 'Allergies'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _medications,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Medications'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _devices,
              decoration: const InputDecoration(labelText: 'Implants or devices'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _physician,
              decoration: const InputDecoration(labelText: 'Physician contact'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hospital,
              decoration:
                  const InputDecoration(labelText: 'Hospital preference'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _instructions,
              maxLines: 2,
              decoration:
                  const InputDecoration(labelText: 'Critical instructions'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Medical Info'),
            ),
          ],
        ),
      ),
    );
  }
}
