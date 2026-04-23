import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants.dart';
import '../models/card_model.dart';
import '../models/festival_model.dart';
import '../services/feed_service.dart';
import '../utils/app_log.dart';

class FeedState {
  final List<CardModel> cards;
  final bool isLoading;
  final String? error;
  final FestivalModel? todayFestival;
  final int page;
  final bool hasMore;
  final String? activeCategoryId;
  final bool isTrending;

  FeedState({
    this.cards = const [],
    this.isLoading = false,
    this.error,
    this.todayFestival,
    this.page = 0,
    this.hasMore = true,
    this.activeCategoryId,
    this.isTrending = false,
  });

  FeedState copyWith({
    List<CardModel>? cards,
    bool? isLoading,
    String? error,
    FestivalModel? todayFestival,
    int? page,
    bool? hasMore,
    String? activeCategoryId,
    bool clearActiveCategory = false,
    bool? isTrending,
    bool clearError = false,
  }) {
    return FeedState(
      cards: cards ?? this.cards,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      todayFestival: todayFestival ?? this.todayFestival,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      activeCategoryId: clearActiveCategory
          ? null
          : (activeCategoryId ?? this.activeCategoryId),
      isTrending: isTrending ?? this.isTrending,
    );
  }
}

final feedServiceProvider = Provider<FeedService>((ref) => FeedService());

class FeedNotifier extends StateNotifier<FeedState> {
  FeedNotifier(this._feed) : super(FeedState());

  final FeedService _feed;

  Future<void> loadFeed() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    await _fetchData(page: 0, isRefresh: true);
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true, clearError: true);
    await _fetchData(page: state.page + 1, isRefresh: false);
  }

  Future<void> refreshFeed() async {
    await loadFeed();
  }

  void filterByTrending() {
    state = state.copyWith(clearActiveCategory: true, isTrending: true);
    loadFeed();
  }

  void filterByCategory(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearActiveCategory: true, isTrending: false);
    } else {
      state = state.copyWith(activeCategoryId: categoryId, isTrending: false);
    }
    loadFeed();
  }

  void clearFilters() {
    state = state.copyWith(clearActiveCategory: true, isTrending: false);
    loadFeed();
  }

  Future<void> _fetchData({required int page, required bool isRefresh}) async {
    try {
      final fr = await _feed.getFeed(
        page: page,
        limit: AppConstants.feedPageSize,
        categoryId: state.activeCategoryId,
        sortByTrending: state.isTrending,
      );

      state = state.copyWith(
        cards: isRefresh ? fr.cards : [...state.cards, ...fr.cards],
        page: page,
        hasMore: fr.hasMore,
        todayFestival: isRefresh ? fr.todayFestival : state.todayFestival,
        isLoading: false,
        clearError: true,
      );
    } catch (e, stack) {
      AppLog.d('Error fetching feed: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'feed_load');
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  return FeedNotifier(ref.read(feedServiceProvider));
});
