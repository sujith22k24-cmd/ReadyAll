/// Home or workplace evacuation plan, step, and go-bag checklist models.
enum EvacuationLocationType {
  home,
  workplace;

  static EvacuationLocationType fromString(String? value) {
    return value == 'workplace'
        ? EvacuationLocationType.workplace
        : EvacuationLocationType.home;
  }
}

class EvacuationStep {
  const EvacuationStep({
    required this.id,
    required this.order,
    required this.title,
    this.details = '',
    this.isCompleted = false,
  });

  final String id;
  final int order;
  final String title;
  final String details;
  final bool isCompleted;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'order': order,
        'title': title,
        'details': details,
        'isCompleted': isCompleted,
      };

  factory EvacuationStep.fromJson(Map<String, dynamic> json) => EvacuationStep(
        id: json['id']?.toString() ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        title: json['title']?.toString() ?? '',
        details: json['details']?.toString() ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.label,
    this.category = 'Essentials',
    this.isPacked = false,
  });

  final String id;
  final String label;
  final String category;
  final bool isPacked;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'category': category,
        'isPacked': isPacked,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Essentials',
        isPacked: json['isPacked'] as bool? ?? false,
      );
}

class EvacuationPlan {
  const EvacuationPlan({
    required this.id,
    required this.locationType,
    required this.locationName,
    this.address = '',
    this.primaryExit = '',
    this.secondaryExit = '',
    this.assemblyPoint = '',
    this.accessibilityBarriers = '',
    this.utilityShutoffNotes = '',
    this.assistanceRoles = '',
    this.lastReviewedAt,
    this.steps = const <EvacuationStep>[],
    this.goBagItems = const <ChecklistItem>[],
  });

  final String id;
  final EvacuationLocationType locationType;
  final String locationName;
  final String address;
  final String primaryExit;
  final String secondaryExit;
  final String assemblyPoint;
  final String accessibilityBarriers;
  final String utilityShutoffNotes;
  final String assistanceRoles;
  final DateTime? lastReviewedAt;
  final List<EvacuationStep> steps;
  final List<ChecklistItem> goBagItems;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'locationType': locationType.name,
        'locationName': locationName,
        'address': address,
        'primaryExit': primaryExit,
        'secondaryExit': secondaryExit,
        'assemblyPoint': assemblyPoint,
        'accessibilityBarriers': accessibilityBarriers,
        'utilityShutoffNotes': utilityShutoffNotes,
        'assistanceRoles': assistanceRoles,
        'lastReviewedAt': lastReviewedAt?.toIso8601String(),
        'steps': steps.map((EvacuationStep s) => s.toJson()).toList(),
        'goBagItems': goBagItems.map((ChecklistItem i) => i.toJson()).toList(),
      };

  factory EvacuationPlan.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawSteps = json['steps'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawItems =
        json['goBagItems'] as List<dynamic>? ?? const <dynamic>[];

    return EvacuationPlan(
      id: json['id']?.toString() ?? '',
      locationType:
          EvacuationLocationType.fromString(json['locationType']?.toString()),
      locationName: json['locationName']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      primaryExit: json['primaryExit']?.toString() ?? '',
      secondaryExit: json['secondaryExit']?.toString() ?? '',
      assemblyPoint: json['assemblyPoint']?.toString() ?? '',
      accessibilityBarriers: json['accessibilityBarriers']?.toString() ?? '',
      utilityShutoffNotes: json['utilityShutoffNotes']?.toString() ?? '',
      assistanceRoles: json['assistanceRoles']?.toString() ?? '',
      lastReviewedAt: DateTime.tryParse(json['lastReviewedAt']?.toString() ?? ''),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(EvacuationStep.fromJson)
          .toList(),
      goBagItems: rawItems
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItem.fromJson)
          .toList(),
    );
  }
}
