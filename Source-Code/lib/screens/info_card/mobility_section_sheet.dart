import 'package:flutter/material.dart';

import '../../models/emergency_profile.dart';
import '../../state/readyall_controller.dart';

/// Modal editor sheet for mobility needs.
class MobilitySectionSheet extends StatefulWidget {
  const MobilitySectionSheet({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<MobilitySectionSheet> createState() => _MobilitySectionSheetState();
}

class _MobilitySectionSheetState extends State<MobilitySectionSheet> {
  late final TextEditingController _aids;
  late final TextEditingController _stairs;
  late final TextEditingController _transfer;
  late final TextEditingController _power;
  late final TextEditingController _animal;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final MobilityNeeds m = widget.controller.state.mobilityNeeds;
    _aids = TextEditingController(text: m.mobilityAids);
    _stairs = TextEditingController(text: m.stairOrLiftConstraints);
    _transfer = TextEditingController(text: m.transferAssistanceNotes);
    _power = TextEditingController(text: m.powerOrBatteryNeeds);
    _animal = TextEditingController(text: m.serviceAnimalInfo);
    _notes = TextEditingController(text: m.additionalNotes);
  }

  @override
  void dispose() {
    _aids.dispose();
    _stairs.dispose();
    _transfer.dispose();
    _power.dispose();
    _animal.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bool ok = await widget.controller.saveEmergencyCard(
      mobility: MobilityNeeds(
        mobilityAids: _aids.text,
        stairOrLiftConstraints: _stairs.text,
        transferAssistanceNotes: _transfer.text,
        powerOrBatteryNeeds: _power.text,
        serviceAnimalInfo: _animal.text,
        additionalNotes: _notes.text,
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
              'Mobility Requirements',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _aids,
              decoration: const InputDecoration(
                labelText: 'Mobility aids (wheelchair, walker, cane)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _stairs,
              decoration: const InputDecoration(
                labelText: 'Stair or lift constraints',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _transfer,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Transfer assistance notes',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _power,
              decoration: const InputDecoration(
                labelText: 'Power or battery needs',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _animal,
              decoration: const InputDecoration(
                labelText: 'Service animal info',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Additional notes'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Mobility Needs'),
            ),
          ],
        ),
      ),
    );
  }
}
