/// Identity, mobility, medical, and communication needs models with JSON support.
class EmergencyProfile {
  const EmergencyProfile({
    this.fullName = '',
    this.preferredLanguage = 'English',
    this.homeAddress = '',
    this.workplaceAddress = '',
    this.bloodType = '',
    this.criticalAlert = '',
    this.notes = '',
  });

  final String fullName;
  final String preferredLanguage;
  final String homeAddress;
  final String workplaceAddress;
  final String bloodType;
  final String criticalAlert;
  final String notes;

  EmergencyProfile copyWith({
    String? fullName,
    String? preferredLanguage,
    String? homeAddress,
    String? workplaceAddress,
    String? bloodType,
    String? criticalAlert,
    String? notes,
  }) =>
      EmergencyProfile(
        fullName: fullName ?? this.fullName,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        homeAddress: homeAddress ?? this.homeAddress,
        workplaceAddress: workplaceAddress ?? this.workplaceAddress,
        bloodType: bloodType ?? this.bloodType,
        criticalAlert: criticalAlert ?? this.criticalAlert,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fullName': fullName,
        'preferredLanguage': preferredLanguage,
        'homeAddress': homeAddress,
        'workplaceAddress': workplaceAddress,
        'bloodType': bloodType,
        'criticalAlert': criticalAlert,
        'notes': notes,
      };

  factory EmergencyProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const EmergencyProfile();
    return EmergencyProfile(
      fullName: json['fullName']?.toString() ?? '',
      preferredLanguage: json['preferredLanguage']?.toString() ?? 'English',
      homeAddress: json['homeAddress']?.toString() ?? '',
      workplaceAddress: json['workplaceAddress']?.toString() ?? '',
      bloodType: json['bloodType']?.toString() ?? '',
      criticalAlert: json['criticalAlert']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class MobilityNeeds {
  const MobilityNeeds({
    this.mobilityAids = '',
    this.stairOrLiftConstraints = '',
    this.transferAssistanceNotes = '',
    this.powerOrBatteryNeeds = '',
    this.serviceAnimalInfo = '',
    this.additionalNotes = '',
  });

  final String mobilityAids;
  final String stairOrLiftConstraints;
  final String transferAssistanceNotes;
  final String powerOrBatteryNeeds;
  final String serviceAnimalInfo;
  final String additionalNotes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'mobilityAids': mobilityAids,
        'stairOrLiftConstraints': stairOrLiftConstraints,
        'transferAssistanceNotes': transferAssistanceNotes,
        'powerOrBatteryNeeds': powerOrBatteryNeeds,
        'serviceAnimalInfo': serviceAnimalInfo,
        'additionalNotes': additionalNotes,
      };

  factory MobilityNeeds.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MobilityNeeds();
    return MobilityNeeds(
      mobilityAids: json['mobilityAids']?.toString() ?? '',
      stairOrLiftConstraints: json['stairOrLiftConstraints']?.toString() ?? '',
      transferAssistanceNotes: json['transferAssistanceNotes']?.toString() ?? '',
      powerOrBatteryNeeds: json['powerOrBatteryNeeds']?.toString() ?? '',
      serviceAnimalInfo: json['serviceAnimalInfo']?.toString() ?? '',
      additionalNotes: json['additionalNotes']?.toString() ?? '',
    );
  }
}

class MedicalNeeds {
  const MedicalNeeds({
    this.conditions = '',
    this.medications = '',
    this.allergies = '',
    this.implantsOrDevices = '',
    this.physicianContact = '',
    this.hospitalPreference = '',
    this.criticalInstructions = '',
  });

  final String conditions;
  final String medications;
  final String allergies;
  final String implantsOrDevices;
  final String physicianContact;
  final String hospitalPreference;
  final String criticalInstructions;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'conditions': conditions,
        'medications': medications,
        'allergies': allergies,
        'implantsOrDevices': implantsOrDevices,
        'physicianContact': physicianContact,
        'hospitalPreference': hospitalPreference,
        'criticalInstructions': criticalInstructions,
      };

  factory MedicalNeeds.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MedicalNeeds();
    return MedicalNeeds(
      conditions: json['conditions']?.toString() ?? '',
      medications: json['medications']?.toString() ?? '',
      allergies: json['allergies']?.toString() ?? '',
      implantsOrDevices: json['implantsOrDevices']?.toString() ?? '',
      physicianContact: json['physicianContact']?.toString() ?? '',
      hospitalPreference: json['hospitalPreference']?.toString() ?? '',
      criticalInstructions: json['criticalInstructions']?.toString() ?? '',
    );
  }
}

class CommunicationNeeds {
  const CommunicationNeeds({
    this.preferredMethods = '',
    this.hearingOrVisionNotes = '',
    this.cognitiveOrSensoryCues = '',
    this.deEscalationTips = '',
    this.keyPhrases = '',
    this.interpreterInfo = '',
  });

  final String preferredMethods;
  final String hearingOrVisionNotes;
  final String cognitiveOrSensoryCues;
  final String deEscalationTips;
  final String keyPhrases;
  final String interpreterInfo;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'preferredMethods': preferredMethods,
        'hearingOrVisionNotes': hearingOrVisionNotes,
        'cognitiveOrSensoryCues': cognitiveOrSensoryCues,
        'deEscalationTips': deEscalationTips,
        'keyPhrases': keyPhrases,
        'interpreterInfo': interpreterInfo,
      };

  factory CommunicationNeeds.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CommunicationNeeds();
    return CommunicationNeeds(
      preferredMethods: json['preferredMethods']?.toString() ?? '',
      hearingOrVisionNotes: json['hearingOrVisionNotes']?.toString() ?? '',
      cognitiveOrSensoryCues: json['cognitiveOrSensoryCues']?.toString() ?? '',
      deEscalationTips: json['deEscalationTips']?.toString() ?? '',
      keyPhrases: json['keyPhrases']?.toString() ?? '',
      interpreterInfo: json['interpreterInfo']?.toString() ?? '',
    );
  }
}
