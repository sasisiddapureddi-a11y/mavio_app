import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/card_model.dart';
import '../services/download_service.dart';

final _downloadService = DownloadService();

class DownloadsNotifier extends StateNotifier<List<CardModel>> {
  DownloadsNotifier() : super([]);

  Future<void> loadDownloads() async {
    state = await _downloadService.getDownloads();
  }

  Future<void> addDownload(CardModel card) async {
    await _downloadService.saveDownload(card);
    state = [card, ...state.where((c) => c.id != card.id)];
  }

  Future<void> removeDownload(String id) async {
    await _downloadService.deleteDownload(id);
    state = state.where((c) => c.id != id).toList();
  }

  Future<bool> isDownloaded(String cardId) =>
      _downloadService.isDownloaded(cardId);
}

final downloadsProvider =
    StateNotifierProvider<DownloadsNotifier, List<CardModel>>(
  (ref) => DownloadsNotifier(),
);
