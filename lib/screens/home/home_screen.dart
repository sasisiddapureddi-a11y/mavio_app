import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/theme.dart';
import '../../models/card_model.dart';
import '../../providers/feed_provider.dart';
import '../../providers/interactions_provider.dart';
import '../../widgets/common/empty_state.dart';
import 'widgets/feed_card.dart';
import '../../providers/user_provider.dart';
import '../../providers/explore_nav_provider.dart';
import 'widgets/home_hub_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(feedProvider.notifier).loadFeed();
      if (!mounted) return;
      final pending = ref.read(exploreNavIntentProvider);
      if (pending != null && !pending.isEmpty) {
        _applyExploreNav(pending);
        ref.read(exploreNavIntentProvider.notifier).state = null;
      }
      if (!mounted) return;
      ref.read(likedCardsProvider.notifier).loadLikedCards();
      ref.read(userInterestsProvider.notifier).loadInterests();
    });
  }

  void _applyExploreNav(ExploreNavIntent intent) {
    final feedNotifier = ref.read(feedProvider.notifier);
    ref.read(homeSearchOverlayProvider.notifier).state = null;
    if (intent.trending) {
      feedNotifier.filterByTrending();
    } else if (intent.categoryId != null) {
      feedNotifier.filterByCategory(intent.categoryId);
    } else {
      feedNotifier.loadFeed();
    }
    if (intent.searchQuery != null && intent.searchQuery!.trim().isNotEmpty) {
      ref.read(homeSearchOverlayProvider.notifier).state =
          intent.searchQuery!.trim();
    }
  }

  List<CardModel> _cardsForHub(List<CardModel> raw) {
    final q = ref.watch(homeSearchOverlayProvider)?.trim().toLowerCase();
    if (q == null || q.isEmpty) return raw;
    return raw.where((c) => _cardMatchesQuery(c, q)).toList();
  }

  bool _cardMatchesQuery(CardModel c, String q) {
    if (c.category.name.toLowerCase().contains(q)) return true;
    if (c.category.slug.toLowerCase().contains(q)) return true;
    for (final t in c.tags) {
      if (t.toLowerCase().contains(q)) return true;
    }
    for (final o in c.occasions) {
      if (o.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ExploreNavIntent?>(exploreNavIntentProvider, (prev, next) {
      if (next == null || next.isEmpty) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _applyExploreNav(next);
        ref.read(exploreNavIntentProvider.notifier).state = null;
      });
    });

    final feed = ref.watch(feedProvider);
    final interests = ref.watch(userInterestsProvider);
    final searchOverlay = ref.watch(homeSearchOverlayProvider);
    final cards = _cardsForHub(feed.cards);

    if (feed.isLoading && feed.cards.isEmpty) {
      return Scaffold(
        backgroundColor: MavioColors.inkDeep,
        body: _ShimmerFeed(),
      );
    }

    if (!feed.isLoading && feed.cards.isEmpty && feed.error != null) {
      return Scaffold(
        backgroundColor: MavioColors.inkDeep,
        body: _ErrorFeed(onRetry: () => ref.read(feedProvider.notifier).loadFeed()),
      );
    }

    if (feed.cards.isEmpty) {
      return const Scaffold(
        backgroundColor: MavioColors.inkDeep,
        body: _EmptyFeed(),
      );
    }

    if (!feed.isLoading && feed.cards.isNotEmpty && cards.isEmpty) {
      return Scaffold(
        backgroundColor: MavioColors.inkDeep,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: MavioEmptyState(
              emoji: '🔎',
              title: 'No matches',
              subtitle:
                  'Nothing matched "${searchOverlay ?? ''}".\nTry another word or clear the filter.',
              actionLabel: 'Clear search',
              onAction: () {
                ref.read(homeSearchOverlayProvider.notifier).state = null;
              },
            ),
          ),
        ),
      );
    }

    final timeBased = _buildTimeBased(cards);
    final trending = _buildTrending(cards);
    final interestBased = _buildInterestBased(cards, interests);
    final festivalPicks = cards.where((c) => c.isFestival).take(7).toList();
    final entertainment = _buildEntertainment(cards);

    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.read(homeSearchOverlayProvider.notifier).state = null;
            await ref.read(feedProvider.notifier).refreshFeed();
          },
          color: const Color(0xFFFF6B00),
          backgroundColor: const Color(0xFF1C1730),
          strokeWidth: 2.5,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const GreetingWidget(),
                      if (searchOverlay != null && searchOverlay.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _SearchFilterChip(
                          label: searchOverlay.trim(),
                          onClear: () =>
                              ref.read(homeSearchOverlayProvider.notifier).state = null,
                        ),
                      ],
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: _FadeIn(
                  delayMs: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: _timeSectionTitle(),
                        subtitle: _timeSectionSubtitle(),
                        actionLabel: 'View All',
                        onAction: () => _openViewer(
                          context,
                          title: _timeSectionTitle(),
                          cards: timeBased,
                          initialIndex: 0,
                        ),
                      ),
                      HorizontalCardList(
                        cards: timeBased,
                        onTapIndex: (i) => _openViewer(
                          context,
                          title: _timeSectionTitle(),
                          cards: timeBased,
                          initialIndex: i,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: _FadeIn(
                  delayMs: 70,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: '🔥 Trending',
                        subtitle: 'What everyone is saving & sharing',
                        actionLabel: 'View All',
                        onAction: () => _openViewer(
                          context,
                          title: 'Trending',
                          cards: trending,
                          initialIndex: 0,
                        ),
                      ),
                      HorizontalCardList(
                        cards: trending,
                        onTapIndex: (i) => _openViewer(
                          context,
                          title: 'Trending',
                          cards: trending,
                          initialIndex: i,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: _FadeIn(
                  delayMs: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: '❤️ Based on Your Interests',
                        subtitle: interests.isEmpty
                            ? 'Add up to 3 interests in Profile settings'
                            : 'Curated from your picks',
                        actionLabel: 'View All',
                        onAction: () => _openViewer(
                          context,
                          title: 'Your interests',
                          cards: interestBased,
                          initialIndex: 0,
                        ),
                      ),
                      HorizontalCardList(
                        cards: interestBased,
                        onTapIndex: (i) => _openViewer(
                          context,
                          title: 'Your interests',
                          cards: interestBased,
                          initialIndex: i,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (festivalPicks.isNotEmpty)
                SliverToBoxAdapter(
                  child: _FadeIn(
                    delayMs: 210,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: '🎉 Festivals',
                          subtitle: feed.todayFestival?.name ?? 'Celebration picks',
                          actionLabel: 'View All',
                          onAction: () => _openViewer(
                            context,
                            title: 'Festivals',
                            cards: festivalPicks,
                            initialIndex: 0,
                          ),
                        ),
                        HorizontalCardList(
                          cards: festivalPicks,
                          onTapIndex: (i) => _openViewer(
                            context,
                            title: 'Festivals',
                            cards: festivalPicks,
                            initialIndex: i,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (entertainment.isNotEmpty)
                SliverToBoxAdapter(
                  child: _FadeIn(
                    delayMs: 280,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: '🎬 Entertainment',
                          subtitle: 'Heroes, heroines & iconic lines',
                          actionLabel: 'View All',
                          onAction: () => _openViewer(
                            context,
                            title: 'Entertainment',
                            cards: entertainment,
                            initialIndex: 0,
                          ),
                        ),
                        HorizontalCardList(
                          cards: entertainment,
                          onTapIndex: (i) => _openViewer(
                            context,
                            title: 'Entertainment',
                            cards: entertainment,
                            initialIndex: i,
                          ),
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                )
              else
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
      floatingActionButton: feed.isLoading
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Updating…',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ],
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  String _timeSectionTitle() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return '🌅 Good Morning';
    if (h >= 12 && h < 18) return '☀️ Motivational & Fun';
    return '🌙 Devotional & Calm';
  }

  String _timeSectionSubtitle() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Sunrise wishes to start the day';
    if (h >= 12 && h < 18) return 'Energy, humor & bold shares';
    return 'Calm, spiritual & night-time vibes';
  }

  List<CardModel> _buildTrending(List<CardModel> all) {
    int score(CardModel c) =>
        c.stats.likes + (c.stats.shares * 3) + (c.stats.downloads * 2);
    final flagged = all.where((c) => c.isTrending).toList();
    if (flagged.length >= 3) {
      flagged.sort((a, b) => score(b).compareTo(score(a)));
      return flagged.take(7).toList();
    }
    final sorted = [...all]..sort((a, b) => score(b).compareTo(score(a)));
    return sorted.take(7).toList();
  }

  List<CardModel> _buildInterestBased(List<CardModel> all, List<String> interests) {
    if (interests.isEmpty) return all.take(7).toList();
    final filtered = all.where((c) => interests.contains(c.category.id)).toList();
    return (filtered.isNotEmpty ? filtered : all).take(7).toList();
  }

  List<CardModel> _buildEntertainment(List<CardModel> all) {
    final r = all.where(_isEntertainmentCard).toList();
    return (r.isNotEmpty ? r : all).take(7).toList();
  }

  bool _isEntertainmentCard(CardModel c) {
    final s = c.category.slug.toLowerCase();
    final n = c.category.name.toLowerCase();
    const keys = [
      'cinema',
      'film',
      'movie',
      'hero',
      'heroine',
      'dialogue',
      'dialog',
    ];
    if (keys.any((k) => s.contains(k) || n.contains(k))) return true;
    return c.tags.any((t) {
      final x = t.toLowerCase();
      return x.contains('hero') ||
          x.contains('dialogue') ||
          x.contains('cinema') ||
          x.contains('movie');
    });
  }

  List<CardModel> _buildTimeBased(List<CardModel> all) {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) {
      final r = all
          .where((c) =>
              c.occasions.any((o) => o.toLowerCase().contains('morning')) ||
              c.tags.any((t) => t.toLowerCase().contains('morning')))
          .toList();
      return (r.isNotEmpty ? r : all).take(7).toList();
    }
    if (h >= 12 && h < 18) {
      final r = all
          .where((c) {
            final slug = c.category.slug.toLowerCase();
            return slug.contains('motivation') ||
                slug.contains('fun') ||
                slug.contains('funny') ||
                c.tags.any((t) {
                  final x = t.toLowerCase();
                  return x.contains('motivation') || x.contains('fun');
                });
          })
          .toList();
      return (r.isNotEmpty ? r : all).take(7).toList();
    }
    final r = all
        .where((c) {
          final slug = c.category.slug.toLowerCase();
          return slug.contains('spiritual') ||
              slug.contains('devotional') ||
              c.tags.any((t) => t.toLowerCase().contains('devotional'));
        })
        .toList();
    return (r.isNotEmpty ? r : all).take(7).toList();
  }

  void _openViewer(
    BuildContext context, {
    required String title,
    required List<CardModel> cards,
    required int initialIndex,
  }) {
    if (cards.isEmpty) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (_, __, ___) => _ViewAllFeedScreen(
          title: title,
          cards: cards,
          initialIndex: initialIndex,
        ),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }
}

class _SearchFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onClear;

  const _SearchFilterChip({
    required this.label,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onClear,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.close,
                size: 16,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewAllFeedScreen extends ConsumerStatefulWidget {
  final String title;
  final List<CardModel> cards;
  final int initialIndex;
  const _ViewAllFeedScreen({
    required this.title,
    required this.cards,
    required this.initialIndex,
  });

  @override
  ConsumerState<_ViewAllFeedScreen> createState() => _ViewAllFeedScreenState();
}

class _ViewAllFeedScreenState extends ConsumerState<_ViewAllFeedScreen> {
  late final PageController _ctrl = PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final cards = widget.cards;
    if (index < cards.length) {
      ref.read(interactionServiceProvider).trackInteraction(cards[index].id, 'view');
    }
    for (int i = index + 1; i <= index + 3 && i < cards.length; i++) {
      precacheImage(CachedNetworkImageProvider(cards[i].imageUrl), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: widget.cards.length,
            itemBuilder: (_, i) => FeedCard(card: widget.cards[i], index: i),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                      ),
                      child: const Icon(Icons.chevron_left, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FadeIn extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const _FadeIn({required this.child, required this.delayMs});

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _scale = Tween<double>(begin: 0.985, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

// ── Feed states ───────────────────────────────────────────────────────────
class _ShimmerFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: MavioColors.inkCard,
      highlightColor: MavioColors.inkSurf,
      child: Container(color: MavioColors.inkCard),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    return const MavioEmptyState(
      emoji: '✨',
      title: 'Content coming soon',
      subtitle: 'We\'re adding fresh cards just for you.\nCheck back soon!',
    );
  }
}

class _ErrorFeed extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorFeed({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return MavioEmptyState(
      emoji: '📶',
      title: 'Couldn\'t load content',
      subtitle: 'Check your connection\nand try again.',
      actionLabel: 'Try Again',
      onAction: onRetry,
    );
  }
}