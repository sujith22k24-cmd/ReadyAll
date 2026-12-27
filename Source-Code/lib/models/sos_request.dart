/// SOS emergency assistance request model synced with the backend.
class SosRequest {
  const SosRequest({
    required this.id,
    required this.description,
    required this.status,
    this.assistanceNeeds = const <String>[],
    this.contactIds = const <String>[],
    this.note = '',
    this.createdAt,
  });

  final String id;
  final String description;
  final String status;
  final List<String> assistanceNeeds;
  final List<String> contactIds;
  final String note;
  final DateTime? createdAt;

  factory SosRequest.fromJson(Map<String, dynamic> json) {
    final List<dynamic> needs =
        json['assistanceNeeds'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> contacts =
        json['contactIds'] as List<dynamic>? ?? const <dynamic>[];
    return SosRequest(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      assistanceNeeds: needs.map((dynamic e) => e.toString()).toList(),
      contactIds: contacts.map((dynamic e) => e.toString()).toList(),
      note: json['note']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }
}
