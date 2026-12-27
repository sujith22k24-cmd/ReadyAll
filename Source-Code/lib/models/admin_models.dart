/// Aggregated admin dashboard and redacted audit log models.
class AdminStats {
  const AdminStats({
    this.totalUsers = 0,
    this.activeUsers = 0,
    this.adminCount = 0,
    this.pendingSos = 0,
    this.activeShares = 0,
  });

  final int totalUsers;
  final int activeUsers;
  final int adminCount;
  final int pendingSos;
  final int activeShares;

  factory AdminStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AdminStats();
    return AdminStats(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      activeUsers: (json['activeUsers'] as num?)?.toInt() ?? 0,
      adminCount: (json['adminCount'] as num?)?.toInt() ?? 0,
      pendingSos: (json['pendingSos'] as num?)?.toInt() ?? 0,
      activeShares: (json['activeShares'] as num?)?.toInt() ?? 0,
    );
  }
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.eventType,
    required this.actorId,
    required this.succeeded,
    this.targetId,
    this.note = '',
    this.createdAt,
  });

  final String id;
  final String eventType;
  final String actorId;
  final bool succeeded;
  final String? targetId;
  final String note;
  final DateTime? createdAt;

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id']?.toString() ?? '',
        eventType: json['eventType']?.toString() ?? '',
        actorId: json['actorId']?.toString() ?? '',
        succeeded: json['succeeded'] as bool? ?? false,
        targetId: json['targetId']?.toString(),
        note: json['note']?.toString() ?? '',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}

class AdminSosSummary {
  const AdminSosSummary({
    required this.id,
    required this.userId,
    required this.status,
    this.assistanceNeedsCount = 0,
    this.contactCount = 0,
    this.hasLocation = false,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String status;
  final int assistanceNeedsCount;
  final int contactCount;
  final bool hasLocation;
  final DateTime? createdAt;

  factory AdminSosSummary.fromJson(Map<String, dynamic> json) =>
      AdminSosSummary(
        id: json['id']?.toString() ?? '',
        userId: json['userId']?.toString() ?? '',
        status: json['status']?.toString() ?? 'pending',
        assistanceNeedsCount:
            (json['assistanceNeedsCount'] as num?)?.toInt() ?? 0,
        contactCount: (json['contactCount'] as num?)?.toInt() ?? 0,
        hasLocation: json['hasLocation'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}
