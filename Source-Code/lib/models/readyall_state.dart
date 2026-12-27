import '../core/constants/app_constants.dart';
import 'app_settings.dart';
import 'emergency_profile.dart';
import 'evacuation_plan.dart';
import 'trusted_contact.dart';

/// Root versioned state cached locally for offline readiness & instant UI load.
class ReadyAllState {
  const ReadyAllState({
    this.schemaVersion = AppConstants.schemaVersion,
    this.profile = const EmergencyProfile(),
    this.mobilityNeeds = const MobilityNeeds(),
    this.medicalNeeds = const MedicalNeeds(),
    this.communicationNeeds = const CommunicationNeeds(),
    this.evacuationPlans = const <EvacuationPlan>[],
    this.contacts = const <TrustedContact>[],
    this.settings = const AppSettings(),
    this.lastUpdated,
  });

  final int schemaVersion;
  final EmergencyProfile profile;
  final MobilityNeeds mobilityNeeds;
  final MedicalNeeds medicalNeeds;
  final CommunicationNeeds communicationNeeds;
  final List<EvacuationPlan> evacuationPlans;
  final List<TrustedContact> contacts;
  final AppSettings settings;
  final DateTime? lastUpdated;

  ReadyAllState copyWith({
    EmergencyProfile? profile,
    MobilityNeeds? mobilityNeeds,
    MedicalNeeds? medicalNeeds,
    CommunicationNeeds? communicationNeeds,
    List<EvacuationPlan>? evacuationPlans,
    List<TrustedContact>? contacts,
    AppSettings? settings,
    DateTime? lastUpdated,
  }) =>
      ReadyAllState(
        schemaVersion: schemaVersion,
        profile: profile ?? this.profile,
        mobilityNeeds: mobilityNeeds ?? this.mobilityNeeds,
        medicalNeeds: medicalNeeds ?? this.medicalNeeds,
        communicationNeeds: communicationNeeds ?? this.communicationNeeds,
        evacuationPlans: evacuationPlans ?? this.evacuationPlans,
        contacts: contacts ?? this.contacts,
        settings: settings ?? this.settings,
        lastUpdated: lastUpdated ?? this.lastUpdated,
      );

  EvacuationPlan? planFor(EvacuationLocationType type) {
    for (final EvacuationPlan plan in evacuationPlans) {
      if (plan.locationType == type) return plan;
    }
    return null;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schemaVersion': schemaVersion,
        'profile': profile.toJson(),
        'mobilityNeeds': mobilityNeeds.toJson(),
        'medicalNeeds': medicalNeeds.toJson(),
        'communicationNeeds': communicationNeeds.toJson(),
        'evacuationPlans':
            evacuationPlans.map((EvacuationPlan p) => p.toJson()).toList(),
        'contacts': contacts.map((TrustedContact c) => c.toJson()).toList(),
        'settings': settings.toJson(),
        'lastUpdated': lastUpdated?.toIso8601String(),
      };

  factory ReadyAllState.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawPlans =
        json['evacuationPlans'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawContacts =
        json['contacts'] as List<dynamic>? ?? const <dynamic>[];

    return ReadyAllState(
      schemaVersion:
          (json['schemaVersion'] as num?)?.toInt() ?? AppConstants.schemaVersion,
      profile: EmergencyProfile.fromJson(
        json['profile'] as Map<String, dynamic>?,
      ),
      mobilityNeeds: MobilityNeeds.fromJson(
        json['mobilityNeeds'] as Map<String, dynamic>?,
      ),
      medicalNeeds: MedicalNeeds.fromJson(
        json['medicalNeeds'] as Map<String, dynamic>?,
      ),
      communicationNeeds: CommunicationNeeds.fromJson(
        json['communicationNeeds'] as Map<String, dynamic>?,
      ),
      evacuationPlans: rawPlans
          .whereType<Map<String, dynamic>>()
          .map(EvacuationPlan.fromJson)
          .toList(),
      contacts: rawContacts
          .whereType<Map<String, dynamic>>()
          .map(TrustedContact.fromJson)
          .toList(),
      settings: AppSettings.fromJson(json['settings'] as Map<String, dynamic>?),
      lastUpdated: DateTime.tryParse(json['lastUpdated']?.toString() ?? ''),
    );
  }
}
