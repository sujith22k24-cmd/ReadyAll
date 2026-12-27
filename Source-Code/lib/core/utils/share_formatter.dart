import '../../models/evacuation_plan.dart';
import '../../models/readyall_state.dart';
import '../../models/trusted_contact.dart';

/// Formats privacy-filtered emergency card and evacuation summaries for sharing.
abstract final class ShareFormatter {
  static String buildForContact({
    required ReadyAllState state,
    required TrustedContact contact,
    String fallbackName = '',
    String fallbackPhone = '',
  }) {
    final List<String> lines = <String>[
      'READYALL EMERGENCY INFORMATION BRIEF',
      'Name: ${state.profile.fullName.isNotEmpty ? state.profile.fullName : fallbackName}',
    ];
    if (fallbackPhone.trim().isNotEmpty) {
      lines.add('Phone: ${fallbackPhone.trim()}');
    }
    if (state.profile.preferredLanguage.trim().isNotEmpty) {
      lines.add('Preferred Language: ${state.profile.preferredLanguage.trim()}');
    }
    if (state.profile.criticalAlert.trim().isNotEmpty) {
      lines.add('ALERT: ${state.profile.criticalAlert.trim()}');
    }

    if (contact.shareMobility) {
      final List<String> mLines = <String>[];
      _add(mLines, 'Mobility Aids', state.mobilityNeeds.mobilityAids);
      _add(mLines, 'Stairs/Lift', state.mobilityNeeds.stairOrLiftConstraints);
      _add(mLines, 'Transfer Help', state.mobilityNeeds.transferAssistanceNotes);
      _add(mLines, 'Power/Battery', state.mobilityNeeds.powerOrBatteryNeeds);
      _add(mLines, 'Service Animal', state.mobilityNeeds.serviceAnimalInfo);
      _add(mLines, 'Notes', state.mobilityNeeds.additionalNotes);
      if (mLines.isNotEmpty) {
        lines.addAll(<String>['', 'MOBILITY NEEDS', ...mLines]);
      }
    }

    if (contact.shareMedical) {
      final List<String> medLines = <String>[];
      _add(medLines, 'Blood Type', state.profile.bloodType);
      _add(medLines, 'Conditions', state.medicalNeeds.conditions);
      _add(medLines, 'Allergies', state.medicalNeeds.allergies);
      _add(medLines, 'Medications', state.medicalNeeds.medications);
      _add(medLines, 'Devices/Implants', state.medicalNeeds.implantsOrDevices);
      _add(medLines, 'Doctor/Clinic', state.medicalNeeds.physicianContact);
      _add(medLines, 'Hospital', state.medicalNeeds.hospitalPreference);
      _add(medLines, 'Instructions', state.medicalNeeds.criticalInstructions);
      if (medLines.isNotEmpty) {
        lines.addAll(<String>['', 'MEDICAL INFORMATION', ...medLines]);
      }
    }

    if (contact.shareCommunication) {
      final List<String> cLines = <String>[];
      _add(cLines, 'Preferred Methods', state.communicationNeeds.preferredMethods);
      _add(cLines, 'Hearing/Vision', state.communicationNeeds.hearingOrVisionNotes);
      _add(cLines, 'Sensory/Cues', state.communicationNeeds.cognitiveOrSensoryCues);
      _add(cLines, 'De-escalation', state.communicationNeeds.deEscalationTips);
      _add(cLines, 'Key Phrases', state.communicationNeeds.keyPhrases);
      _add(cLines, 'Interpreter', state.communicationNeeds.interpreterInfo);
      if (cLines.isNotEmpty) {
        lines.addAll(<String>['', 'COMMUNICATION NEEDS', ...cLines]);
      }
    }

    if (contact.shareEvacuation && state.evacuationPlans.isNotEmpty) {
      final List<String> evLines = <String>[];
      for (final EvacuationPlan plan in state.evacuationPlans) {
        final String heading = plan.locationType == EvacuationLocationType.workplace
            ? '[Workplace Plan] ${plan.locationName}'
            : '[Home Plan] ${plan.locationName}';
        evLines.add(heading.trim());
        _add(evLines, 'Address', plan.address);
        _add(evLines, 'Primary Exit', plan.primaryExit);
        _add(evLines, 'Backup Exit', plan.secondaryExit);
        _add(evLines, 'Assembly Point', plan.assemblyPoint);
        _add(evLines, 'Barriers', plan.accessibilityBarriers);
        _add(evLines, 'Shutoffs', plan.utilityShutoffNotes);
        _add(evLines, 'Assistance', plan.assistanceRoles);
      }
      if (evLines.isNotEmpty) {
        lines.addAll(<String>['', 'EVACUATION PLAN', ...evLines]);
      }
    }

    return lines.join('\n');
  }

  static void _add(List<String> target, String label, String value) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      target.add('$label: $trimmed');
    }
  }
}
