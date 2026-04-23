import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/card_model.dart';
import '../services/download_service.dart';

final _downloadService = DownloadService();

class DownloadEntry {
  final CardModel card;
  final DateTime downloadedAt;
  const DownloadEntry({required this.card, required this.downloadedAt});
}

class DownloadsNotifier extends StateNotifier<List<DownloadEntry>> {
  DownloadsNotifier() : super([]);

  Future<void> loadDownloads() async {
    final entries = await _downloadService.getDownloads();
    state = entries.reversed
        .map((e) => DownloadEntry(
              card: CardModel.fromJson(
                  Map<String, dynamic>.from(e['card'] as Map)),
              downloadedAt: DateTime.parse(e['downloadedAt'] as String),
            ))
        .toList();
  }

  Future<void> addDownload(CardModel card) async {
    await _downloadService.saveDownload(card);
    state = [
      DownloadEntry(card: card, downloadedAt: DateTime.now()),
      ...state.where((e) => e.card.id != card.id),
    ];
  }

  Future<void> removeDownload(String id) async {
    await _downloadService.deleteDownload(id);
    state = state.where((e) => e.card.id != id).toList();
  }

  Future<bool> isDownloaded(String cardId) =>
      _downloadService.isDownloaded(cardId);
}

final downloadsProvider =
    StateNotifierProvider<DownloadsNotifier, List<DownloadEntry>>(
  (ref) => DownloadsNotifier(),
);
