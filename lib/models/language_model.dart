class LanguageModel {
  final String id;
  final String code;
  final String name;

  const LanguageModel({
    required this.id,
    required this.code,
    required this.name,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) => LanguageModel(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? 'te',
        name: json['name'] as String? ?? 'Telugu',
      );

  Map<String, dynamic> toJson() => {'id': id, 'code': code, 'name': name};
}
