import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/card_model.dart';

class DownloadService {
  static const _boxName = 'downloads';

  Future<Box> _box() => Hive.openBox(_boxName);

  Future<void> saveDownload(CardModel card) async {
    final box = await _box();
    await box.put(card.id, jsonEncode(_cardToMap(card)));
  }

  Future<List<CardModel>> getDownloads() async {
    final box = await _box();
    return box.values
        .map((v) => CardModel.fromJson(jsonDecode(v as String) as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  Future<bool> isDownloaded(String cardId) async {
    final box = await _box();
    return box.containsKey(cardId);
  }

  Future<void> deleteDownload(String cardId) async {
    final box = await _box();
    await box.delete(cardId);
  }

  Map<String, dynamic> _cardToMap(CardModel card) => {
        'id': card.id,
        'image_url': card.imageUrl,
        'thumb_url': card.thumbUrl,
        'category': {
          'id': card.category.id,
          'slug': card.category.slug,
          'name': card.category.name,
          'emoji': card.category.emoji,
          'color_hex': card.category.colorHex,
        },
        'language': {
          'id': card.language.id,
          'code': card.language.code,
          'name': card.language.name,
        },
        'occasions': card.occasions,
        'tags': card.tags,
        'priority': card.priority,
        'like_count': card.stats.likes,
        'share_count': card.stats.shares,
        'download_count': card.stats.downloads,
        'view_count': card.stats.views,
        'is_liked': card.isLiked,
        'is_festival': card.isFestival,
        'created_at': card.createdAt.toIso8601String(),
      };
}
