import 'package:flutter/material.dart';

import '../../models/emergency_profile.dart';
import '../../state/readyall_controller.dart';

/// Modal editor sheet for communication requirements.
class CommunicationSectionSheet extends StatefulWidget {
  const CommunicationSectionSheet({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<CommunicationSectionSheet> createState() =>
      _CommunicationSectionSheetState();
}

class _CommunicationSectionSheetState extends State<CommunicationSectionSheet> {
  late final TextEditingController _methods;
  late final TextEditingController _hearingVision;
  late final TextEditingController _sensory;
  late final TextEditingController _deEscalation;
  late final TextEditingController _phrases;
  late final TextEditingController _interpreter;

  @override
  void initState() {
    super.initState();
    final CommunicationNeeds c = widget.controller.state.communicationNeeds;
    _methods = TextEditingController(text: c.preferredMethods);
    _hearingVision = TextEditingController(text: c.hearingOrVisionNotes);
    _sensory = TextEditingController(text: c.cognitiveOrSensoryCues);
    _deEscalation = TextEditingController(text: c.deEscalationTips);
    _phrases = TextEditingController(text: c.keyPhrases);
    _interpreter = TextEditingController(text: c.interpreterInfo);
  }

  @override
  void dispose() {
    _methods.dispose();
    _hearingVision.dispose();
    _sensory.dispose();
    _deEscalation.dispose();
    _phrases.dispose();
    _interpreter.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bool ok = await widget.controller.saveEmergencyCard(
      communication: CommunicationNeeds(
        preferredMethods: _methods.text,
        hearingOrVisionNotes: _hearingVision.text,
        cognitiveOrSensoryCues: _sensory.text,
        deEscalationTips: _deEscalation.text,
        keyPhrases: _phrases.text,
        interpreterInfo: _interpreter.text,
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
              'Communication Needs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _methods,
              decoration: const InputDecoration(
                labelText: 'Preferred methods (text, sign language, AAC)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hearingVision,
              decoration:
                  const InputDecoration(labelText: 'Hearing or vision notes'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _sensory,
              decoration:
                  const InputDecoration(labelText: 'Cognitive or sensory cues'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _deEscalation,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'De-escalation tips'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phrases,
              maxLines: 2,
              decoration:
                  const InputDecoration(labelText: 'Key responder phrases'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _interpreter,
              decoration: const InputDecoration(labelText: 'Interpreter info'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Communication Needs'),
            ),
          ],
        ),
      ),
    );
  }
}
