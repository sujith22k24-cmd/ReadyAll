/// Authenticated ReadyAll user account model returned by the backend.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    this.role = 'user',
    this.isActive = true,
    this.preferredLanguage = 'English',
    this.homeAddress = '',
    this.workplaceAddress = '',
    this.createdAt,
    this.lastLoginAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String role;
  final bool isActive;
  final String preferredLanguage;
  final String homeAddress;
  final String workplaceAddress;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  bool get isAdmin => role == 'admin' && isActive;

  UserAccount copyWith({
    String? fullName,
    String? mobileNumber,
    String? role,
    bool? isActive,
    String? preferredLanguage,
    String? homeAddress,
    String? workplaceAddress,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      homeAddress: homeAddress ?? this.homeAddress,
      workplaceAddress: workplaceAddress ?? this.workplaceAddress,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'fullName': fullName,
        'email': email,
        'mobileNumber': mobileNumber,
        'role': role,
        'isActive': isActive,
        'preferredLanguage': preferredLanguage,
        'homeAddress': homeAddress,
        'workplaceAddress': workplaceAddress,
        'createdAt': createdAt?.toIso8601String(),
        'lastLoginAt': lastLoginAt?.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      role: json['role']?.toString() ?? 'user',
      isActive: json['isActive'] as bool? ?? true,
      preferredLanguage: json['preferredLanguage']?.toString() ?? 'English',
      homeAddress: json['homeAddress']?.toString() ?? '',
      workplaceAddress: json['workplaceAddress']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      lastLoginAt: DateTime.tryParse(json['lastLoginAt']?.toString() ?? ''),
    );
  }
}
