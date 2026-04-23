import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One-shot intent when navigating from Explore → Home (filter / search).
class ExploreNavIntent {
  final bool trending;
  final String? categoryId;
  final String? searchQuery;

  const ExploreNavIntent({
    this.trending = false,
    this.categoryId,
    this.searchQuery,
  });

  bool get isEmpty =>
      !trending && categoryId == null && (searchQuery == null || searchQuery!.trim().isEmpty);

  ExploreNavIntent clear() => const ExploreNavIntent();
}

final exploreNavIntentProvider = StateProvider<ExploreNavIntent?>((ref) => null);

/// Client-side filter on Home (from Explore search); cleared on refresh.
final homeSearchOverlayProvider = StateProvider<String?>((ref) => null);
