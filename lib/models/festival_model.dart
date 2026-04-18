class FestivalModel {
  final String id;
  final String name;
  final String teluguName;
  final DateTime? festivalDate;

  const FestivalModel({
    required this.id,
    required this.name,
    required this.teluguName,
    this.festivalDate,
  });

  factory FestivalModel.fromJson(Map<String, dynamic> json) => FestivalModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        teluguName: json['telugu_name'] as String? ?? '',
        festivalDate: json['festival_date'] != null
            ? DateTime.tryParse(json['festival_date'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'telugu_name': teluguName,
        'festival_date': festivalDate?.toIso8601String(),
      };
}
