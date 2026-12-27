/// Trusted neighbour, caregiver, family, or responder contact and share models.
enum ContactRole {
  neighbour,
  caregiver,
  family,
  responder,
  warden;

  static ContactRole fromString(String? value) {
    return ContactRole.values.firstWhere(
      (ContactRole r) => r.name == value,
      orElse: () => ContactRole.neighbour,
    );
  }

  String get label {
    switch (this) {
      case ContactRole.neighbour:
        return 'Neighbour';
      case ContactRole.caregiver:
        return 'Caregiver';
      case ContactRole.family:
        return 'Family';
      case ContactRole.responder:
        return 'Responder';
      case ContactRole.warden:
        return 'Warden';
    }
  }
}

class TrustedContact {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    this.email = '',
    this.notes = '',
    this.priority = 1,
    this.shareMobility = true,
    this.shareMedical = false,
    this.shareCommunication = true,
    this.shareEvacuation = true,
  });

  final String id;
  final String name;
  final ContactRole role;
  final String phone;
  final String email;
  final String notes;
  final int priority;
  final bool shareMobility;
  final bool shareMedical;
  final bool shareCommunication;
  final bool shareEvacuation;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'role': role.name,
        'phone': phone,
        'email': email,
        'notes': notes,
        'priority': priority,
        'shareMobility': shareMobility,
        'shareMedical': shareMedical,
        'shareCommunication': shareCommunication,
        'shareEvacuation': shareEvacuation,
      };

  factory TrustedContact.fromJson(Map<String, dynamic> json) => TrustedContact(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        role: ContactRole.fromString(json['role']?.toString()),
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        notes: json['notes']?.toString() ?? '',
        priority: (json['priority'] as num?)?.toInt() ?? 1,
        shareMobility: json['shareMobility'] as bool? ?? true,
        shareMedical: json['shareMedical'] as bool? ?? false,
        shareCommunication: json['shareCommunication'] as bool? ?? true,
        shareEvacuation: json['shareEvacuation'] as bool? ?? true,
      );
}

class ShareRecord {
  const ShareRecord({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.includedFields,
    required this.status,
    this.consentConfirmedAt,
    this.revokedAt,
  });

  final String id;
  final String contactId;
  final String contactName;
  final List<String> includedFields;
  final String status;
  final DateTime? consentConfirmedAt;
  final DateTime? revokedAt;

  bool get isActive => status == 'active';

  factory ShareRecord.fromJson(Map<String, dynamic> json) {
    final List<dynamic> fields =
        json['includedFields'] as List<dynamic>? ?? const <dynamic>[];
    return ShareRecord(
      id: json['id']?.toString() ?? '',
      contactId: json['contactId']?.toString() ?? '',
      contactName: json['contactName']?.toString() ?? '',
      includedFields: fields.map((dynamic e) => e.toString()).toList(),
      status: json['status']?.toString() ?? 'active',
      consentConfirmedAt:
          DateTime.tryParse(json['consentConfirmedAt']?.toString() ?? ''),
      revokedAt: DateTime.tryParse(json['revokedAt']?.toString() ?? ''),
    );
  }
}
