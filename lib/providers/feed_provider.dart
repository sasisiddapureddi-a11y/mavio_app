import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/card_model.dart';
import '../models/festival_model.dart';
import '../services/feed_service.dart';

final feedServiceProvider = Provider<FeedService>((ref) => FeedService());

class FeedState {
  final List<CardModel> cards;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? error;
  final FestivalModel? todayFestival;
  final String? activeCategoryId;
  final String? occasionFilter;
  final bool isTrending;

  const FeedState({
    this.cards = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 0,
    this.error,
    this.todayFestival,
    this.activeCategoryId,
    this.occasionFilter,
    this.isTrending = false,
  });

  FeedState copyWith({
    List<CardModel>? cards,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? error,
    FestivalModel? todayFestival,
    String? activeCategoryId,
    String? occasionFilter,
    bool? isTrending,
    bool clearError = false,
    bool clearFestival = false,
    bool clearCategory = false,
  }) =>
      FeedState(
        cards: cards ?? this.cards,
        isLoading: isLoading ?? this.isLoading,
        hasMore: hasMore ?? this.hasMore,
        page: page ?? this.page,
        error: clearError ? null : error ?? this.error,
        todayFestival:
            clearFestival ? null : todayFestival ?? this.todayFestival,
        activeCategoryId:
            clearCategory ? null : activeCategoryId ?? this.activeCategoryId,
        occasionFilter: occasionFilter ?? this.occasionFilter,
        isTrending: isTrending ?? this.isTrending,
      );
}

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedService _service;

  FeedNotifier(this._service) : super(const FeedState());

  Future<void> loadFeed() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _service.getFeed(
        page: 0,
        categoryId: state.activeCategoryId,
        occasion: state.occasionFilter,
        sortByTrending: state.isTrending,
      );
      state = state.copyWith(
        cards: res.cards,
        hasMore: res.hasMore,
        page: 1,
        isLoading: false,
        todayFestival: res.todayFestival,
        clearFestival: res.todayFestival == null,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true);
    try {
      final res = await _service.getFeed(
        page: state.page,
        categoryId: state.activeCategoryId,
        occasion: state.occasionFilter,
        sortByTrending: state.isTrending,
      );
      state = state.copyWith(
        cards: [...state.cards, ...res.cards],
        hasMore: res.hasMore,
        page: state.page + 1,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshFeed() async {
    state = const FeedState();
    await loadFeed();
  }

  Future<void> filterByCategory(String? categoryId) async {
    state = FeedState(activeCategoryId: categoryId);
    await loadFeed();
  }

  Future<void> filterByOccasion(String occasion) async {
    state = FeedState(occasionFilter: occasion);
    await loadFeed();
  }

  Future<void> filterByTrending() async {
    state = const FeedState(isTrending: true);
    await loadFeed();
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final service = ref.watch(feedServiceProvider);
  return FeedNotifier(service);
});
