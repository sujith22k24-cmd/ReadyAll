import 'package:flutter/material.dart';

import '../../models/emergency_profile.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/section_card.dart';

/// High-contrast, large-text responder view of the emergency information card.
class InfoCardPreviewScreen extends StatelessWidget {
  const InfoCardPreviewScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final EmergencyProfile profile = controller.state.profile;
        final MobilityNeeds mobility = controller.state.mobilityNeeds;
        final MedicalNeeds medical = controller.state.medicalNeeds;
        final CommunicationNeeds comm = controller.state.communicationNeeds;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Responder Card')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        profile.fullName.isNotEmpty
                            ? profile.fullName
                            : (controller.currentUser?.fullName ?? 'Unnamed User'),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: scheme.onErrorContainer,
                            ),
                      ),
                      const SizedBox(height: 6),
                      if (profile.bloodType.isNotEmpty)
                        Text(
                          'Blood Type: ${profile.bloodType}',
                          style: TextStyle(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      if (profile.criticalAlert.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          'ALERT: ${profile.criticalAlert}',
                          style: TextStyle(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _previewSection('Mobility Needs', <String, String>{
                'Aids': mobility.mobilityAids,
                'Stairs / Lift': mobility.stairOrLiftConstraints,
                'Transfer Help': mobility.transferAssistanceNotes,
                'Power / Battery': mobility.powerOrBatteryNeeds,
                'Service Animal': mobility.serviceAnimalInfo,
                'Notes': mobility.additionalNotes,
              }),
              const SizedBox(height: 12),
              _previewSection('Medical Info (User-Provided)', <String, String>{
                'Allergies': medical.allergies,
                'Conditions': medical.conditions,
                'Medications': medical.medications,
                'Devices / Implants': medical.implantsOrDevices,
                'Doctor / Clinic': medical.physicianContact,
                'Hospital': medical.hospitalPreference,
                'Instructions': medical.criticalInstructions,
              }),
              const SizedBox(height: 12),
              _previewSection('Communication Needs', <String, String>{
                'Preferred Methods': comm.preferredMethods,
                'Hearing / Vision': comm.hearingOrVisionNotes,
                'Sensory Cues': comm.cognitiveOrSensoryCues,
                'De-escalation': comm.deEscalationTips,
                'Key Phrases': comm.keyPhrases,
                'Interpreter': comm.interpreterInfo,
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _previewSection(String title, Map<String, String> entries) {
    final List<MapEntry<String, String>> nonEmpty = entries.entries
        .where((MapEntry<String, String> e) => e.value.trim().isNotEmpty)
        .toList();

    return SectionCard(
      title: title,
      child: nonEmpty.isEmpty
          ? const Text('Not provided yet.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: nonEmpty
                  .map(
                    (MapEntry<String, String> e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${e.key}: ${e.value}',
                        style: const TextStyle(fontSize: 16.5),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
