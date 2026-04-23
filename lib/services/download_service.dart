import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/constants.dart';
import '../models/card_model.dart';

class DownloadService {
  static const _boxName = AppConstants.downloadsBox;
  static const _listKey = AppConstants.downloadListKey;

  Future<Box> _box() => Hive.openBox(_boxName);

  Future<void> saveDownload(CardModel card) async {
    final box = await _box();
    final List<dynamic> existing =
        List<dynamic>.from((box.get(_listKey) as List?) ?? []);
    existing.removeWhere((e) {
      final decoded = jsonDecode(e as String) as Map<String, dynamic>;
      return (decoded['card'] as Map<String, dynamic>)['id'] == card.id;
    });
    existing.add(jsonEncode({
      'card': _cardToMap(card),
      'downloadedAt': DateTime.now().toIso8601String(),
    }));
    await box.put(_listKey, existing);
  }

  Future<List<Map<String, dynamic>>> getDownloads() async {
    final box = await _box();
    final List<dynamic> raw =
        List<dynamic>.from((box.get(_listKey) as List?) ?? []);
    return raw
        .map((e) => jsonDecode(e as String) as Map<String, dynamic>)
        .toList();
  }

  Future<bool> isDownloaded(String cardId) async {
    final box = await _box();
    final List<dynamic> raw =
        List<dynamic>.from((box.get(_listKey) as List?) ?? []);
    return raw.any((e) {
      final decoded = jsonDecode(e as String) as Map<String, dynamic>;
      return (decoded['card'] as Map<String, dynamic>)['id'] == cardId;
    });
  }

  Future<void> deleteDownload(String cardId) async {
    final box = await _box();
    final List<dynamic> existing =
        List<dynamic>.from((box.get(_listKey) as List?) ?? []);
    existing.removeWhere((e) {
      final decoded = jsonDecode(e as String) as Map<String, dynamic>;
      return (decoded['card'] as Map<String, dynamic>)['id'] == cardId;
    });
    await box.put(_listKey, existing);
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
