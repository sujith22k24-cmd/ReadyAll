import '../../models/evacuation_plan.dart';
import '../../models/readyall_state.dart';

/// Readiness breakdown mirroring the backend 7-section formula.
class ReadinessSummary {
  const ReadinessSummary({
    required this.percentage,
    required this.completedSections,
    required this.totalSections,
    required this.profileDone,
    required this.mobilityDone,
    required this.medicalDone,
    required this.communicationDone,
    required this.homePlanDone,
    required this.workplacePlanDone,
    required this.contactsDone,
  });

  final int percentage;
  final int completedSections;
  final int totalSections;
  final bool profileDone;
  final bool mobilityDone;
  final bool medicalDone;
  final bool communicationDone;
  final bool homePlanDone;
  final bool workplacePlanDone;
  final bool contactsDone;

  double get progress => totalSections == 0 ? 0 : completedSections / totalSections;
}

/// Computes overall and per-section emergency readiness percentages.
abstract final class ReadinessCalculator {
  static ReadinessSummary calculate(ReadyAllState state) {
    bool anyNonEmpty(List<String> values) =>
        values.any((String v) => v.trim().isNotEmpty);

    final bool profileDone = anyNonEmpty(<String>[
      state.profile.fullName,
      state.profile.homeAddress,
      state.profile.bloodType,
      state.profile.criticalAlert,
    ]);
    final bool mobilityDone = anyNonEmpty(<String>[
      state.mobilityNeeds.mobilityAids,
      state.mobilityNeeds.stairOrLiftConstraints,
      state.mobilityNeeds.transferAssistanceNotes,
      state.mobilityNeeds.powerOrBatteryNeeds,
      state.mobilityNeeds.serviceAnimalInfo,
    ]);
    final bool medicalDone = anyNonEmpty(<String>[
      state.medicalNeeds.conditions,
      state.medicalNeeds.medications,
      state.medicalNeeds.allergies,
      state.medicalNeeds.criticalInstructions,
    ]);
    final bool communicationDone = anyNonEmpty(<String>[
      state.communicationNeeds.preferredMethods,
      state.communicationNeeds.hearingOrVisionNotes,
      state.communicationNeeds.deEscalationTips,
      state.communicationNeeds.keyPhrases,
    ]);

    bool planComplete(EvacuationLocationType type) {
      for (final EvacuationPlan plan in state.evacuationPlans) {
        if (plan.locationType == type &&
            (plan.primaryExit.trim().isNotEmpty ||
                plan.assemblyPoint.trim().isNotEmpty ||
                plan.steps.isNotEmpty)) {
          return true;
        }
      }
      return false;
    }

    final bool homePlanDone = planComplete(EvacuationLocationType.home);
    final bool workplacePlanDone = planComplete(EvacuationLocationType.workplace);
    final bool contactsDone = state.contacts.isNotEmpty;

    final List<bool> flags = <bool>[
      profileDone,
      mobilityDone,
      medicalDone,
      communicationDone,
      homePlanDone,
      workplacePlanDone,
      contactsDone,
    ];
    final int completed = flags.where((bool b) => b).length;
    final int percentage = ((completed / flags.length) * 100).round();

    return ReadinessSummary(
      percentage: percentage,
      completedSections: completed,
      totalSections: flags.length,
      profileDone: profileDone,
      mobilityDone: mobilityDone,
      medicalDone: medicalDone,
      communicationDone: communicationDone,
      homePlanDone: homePlanDone,
      workplacePlanDone: workplacePlanDone,
      contactsDone: contactsDone,
    );
  }
}
