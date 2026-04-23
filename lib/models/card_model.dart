import 'category_model.dart';
import 'festival_model.dart';
import 'language_model.dart';

class CardStats {
  final int likes;
  final int shares;
  final int downloads;
  final int views;

  const CardStats({
    this.likes = 0,
    this.shares = 0,
    this.downloads = 0,
    this.views = 0,
  });

  factory CardStats.fromJson(Map<String, dynamic> json) => CardStats(
        likes: json['like_count'] as int? ?? 0,
        shares: json['share_count'] as int? ?? 0,
        downloads: json['download_count'] as int? ?? 0,
        views: json['view_count'] as int? ?? 0,
      );
}

class CardModel {
  final String id;
  final String imageUrl;
  final String thumbUrl;
  final CategoryModel category;
  final LanguageModel language;
  final FestivalModel? festival;
  final List<String> occasions;
  final List<String> tags;
  final int priority;
  final CardStats stats;
  final bool isLiked;
  final bool isFestival;
  final bool isTrending;
  final DateTime createdAt;

  const CardModel({
    required this.id,
    required this.imageUrl,
    required this.thumbUrl,
    required this.category,
    required this.language,
    this.festival,
    required this.occasions,
    required this.tags,
    required this.priority,
    required this.stats,
    required this.isLiked,
    required this.isFestival,
    this.isTrending = false,
    required this.createdAt,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] is Map
        ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
        : const CategoryModel(
            id: '',
            slug: 'general',
            name: 'General',
            emoji: '📌',
            colorHex: '#FF6B00',
          );

    final lang = json['language'] is Map
        ? LanguageModel.fromJson(json['language'] as Map<String, dynamic>)
        : const LanguageModel(id: '', code: 'te', name: 'Telugu');

    final fest = json['festival'] is Map
        ? FestivalModel.fromJson(json['festival'] as Map<String, dynamic>)
        : null;

    return CardModel(
      id: json['id'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      thumbUrl: json['thumb_url'] as String? ??
          json['image_url'] as String? ?? '',
      category: cat,
      language: lang,
      festival: fest,
      occasions: (json['occasions'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      priority: json['priority'] as int? ?? 0,
      stats: CardStats.fromJson(json),
      isLiked: json['is_liked'] as bool? ?? false,
      isFestival: fest != null || (json['is_festival'] as bool? ?? false),
      isTrending: json['is_trending'] as bool? ?? json['trending'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  CardModel copyWith({bool? isLiked}) => CardModel(
        id: id,
        imageUrl: imageUrl,
        thumbUrl: thumbUrl,
        category: category,
        language: language,
        festival: festival,
        occasions: occasions,
        tags: tags,
        priority: priority,
        stats: stats,
        isLiked: isLiked ?? this.isLiked,
        isFestival: isFestival,
        isTrending: isTrending,
        createdAt: createdAt,
      );
}
