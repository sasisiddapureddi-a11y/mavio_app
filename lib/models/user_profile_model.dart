class UserProfileModel {
  final String id;
  final String phone;
  final String? languageId;
  final bool isOnboarded;

  const UserProfileModel({
    required this.id,
    required this.phone,
    this.languageId,
    required this.isOnboarded,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        id: json['id'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        languageId: json['language_id'] as String?,
        isOnboarded: json['is_onboarded'] as bool? ?? false,
      );

  UserProfileModel copyWith({
    String? languageId,
    bool? isOnboarded,
  }) =>
      UserProfileModel(
        id: id,
        phone: phone,
        languageId: languageId ?? this.languageId,
        isOnboarded: isOnboarded ?? this.isOnboarded,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'language_id': languageId,
        'is_onboarded': isOnboarded,
      };
}
