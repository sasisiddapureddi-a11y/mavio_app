class UserProfileModel {
  final String id;
  final String phone;
  final String? languageId;
  final String? languageCode;
  final bool isOnboarded;

  const UserProfileModel({
    required this.id,
    required this.phone,
    this.languageId,
    this.languageCode,
    required this.isOnboarded,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final langJoin = json['languages'];
    final code = langJoin is Map ? langJoin['code'] as String? : null;
    return UserProfileModel(
      id: json['id'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      languageId: json['language_id'] as String?,
      languageCode: code,
      isOnboarded: json['is_onboarded'] as bool? ?? false,
    );
  }

  UserProfileModel copyWith({
    String? languageId,
    String? languageCode,
    bool? isOnboarded,
  }) =>
      UserProfileModel(
        id: id,
        phone: phone,
        languageId: languageId ?? this.languageId,
        languageCode: languageCode ?? this.languageCode,
        isOnboarded: isOnboarded ?? this.isOnboarded,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'language_id': languageId,
        'is_onboarded': isOnboarded,
      };
}
