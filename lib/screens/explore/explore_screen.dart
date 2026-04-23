import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/card_model.dart';
import '../../models/category_model.dart';
import '../../providers/categories_provider.dart';
import '../../providers/explore_nav_provider.dart';
import '../../providers/feed_provider.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedOccasion = 'All';

  final List<String> _occasions = [
    'All', 'Good Morning', 'Motivation', 'Devotional', 'Birthday', 'Wedding'
  ];

  void _goHome({
    bool trending = false,
    String? categoryId,
    String? searchQuery,
  }) {
    ref.read(exploreNavIntentProvider.notifier).state = ExploreNavIntent(
      trending: trending,
      categoryId: categoryId,
      searchQuery: searchQuery,
    );
    context.go('/home');
  }

  String? _categoryIdMatching(List<CategoryModel> cats, List<String> keywords) {
    for (final c in cats) {
      final slug = c.slug.toLowerCase();
      final name = c.name.toLowerCase();
      for (final k in keywords) {
        if (slug.contains(k) || name.contains(k)) return c.id;
      }
    }
    return null;
  }

  List<String> _trendingSearchTerms(List<CardModel> cards) {
    final seen = <String>{};
    final out = <String>[];
    for (final c in cards) {
      for (final t in c.tags) {
        final s = t.trim();
        if (s.length < 3 || s.length > 24) continue;
        final key = s.toLowerCase();
        if (seen.add(key)) out.add(s);
        if (out.length >= 8) return out;
      }
    }
    const fallback = [
      'Good morning',
      'Love quotes',
      'Pawan Kalyan',
      'Festival wishes',
      'Motivation',
      'Friendship',
      'Devotional',
      'Cinema dialogues',
    ];
    for (final f in fallback) {
      if (seen.add(f.toLowerCase())) out.add(f);
      if (out.length >= 8) break;
    }
    return out;
  }

  void _applyOccasion(String occ) {
    setState(() => _selectedOccasion = occ);
    final cats = ref.read(categoriesProvider).valueOrNull ?? [];
    if (occ == 'All') {
      ref.read(feedProvider.notifier).clearFilters();
      ref.read(exploreNavIntentProvider.notifier).state = const ExploreNavIntent();
      ref.read(homeSearchOverlayProvider.notifier).state = null;
      context.go('/home');
      return;
    }
    final keywords = <String, List<String>>{
      'Good Morning': ['morning', 'subhodayam', 'good-morning'],
      'Motivation': ['motivation', 'inspire', 'daily'],
      'Devotional': ['devotional', 'spiritual', 'bhakti'],
      'Birthday': ['birthday', 'janmadina'],
      'Wedding': ['wedding', 'marriage', 'vivaham'],
    }[occ] ??
        [occ.toLowerCase()];
    final id = _categoryIdMatching(cats, keywords);
    if (id != null) {
      _goHome(categoryId: id);
    } else {
      _goHome(searchQuery: occ.toLowerCase());
    }
  }

  void _applyIntent(String label, List<String> keywords) {
    final cats = ref.read(categoriesProvider).valueOrNull ?? [];
    final id = _categoryIdMatching(cats, keywords);
    if (id != null) {
      _goHome(categoryId: id);
    } else {
      _goHome(searchQuery: keywords.first);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final cats = catsAsync.valueOrNull ?? const [];
    final feed = ref.watch(feedProvider);
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: CustomScrollView(
        slivers: [
          // Sticky Header with Search
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: MavioColors.inkDeep.withValues(alpha: 0.98),
            expandedHeight: 120,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 50, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        'Explore',
                        style: TextStyle(
                          fontFamily: 'Baloo 2',
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (q) {
                            final t = q.trim();
                            if (t.isEmpty) return;
                            _goHome(searchQuery: t);
                          },
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search quotes, occasions, actors…',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.white.withValues(alpha: 0.55),
                              size: 18,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, size: 16, color: Colors.white60),
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                          onChanged: (val) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Intent shortcuts (always navigate / filter)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jump in',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.45),
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _IntentChip(
                        label: 'Good Morning',
                        icon: Icons.wb_sunny_outlined,
                        onTap: () => _applyIntent('Good Morning', ['morning', 'good morning']),
                      ),
                      _IntentChip(
                        label: 'Love',
                        icon: Icons.favorite_border,
                        onTap: () => _applyIntent('Love', ['love', 'romance']),
                      ),
                      _IntentChip(
                        label: 'Motivation',
                        icon: Icons.bolt_outlined,
                        onTap: () => _applyIntent('Motivation', ['motivation', 'inspire']),
                      ),
                      _IntentChip(
                        label: 'Devotional',
                        icon: Icons.self_improvement,
                        onTap: () => _applyIntent('Devotional', ['devotional', 'spiritual']),
                      ),
                      _IntentChip(
                        label: 'Festivals',
                        icon: Icons.celebration_outlined,
                        onTap: () => _applyIntent('Festivals', ['festival', 'festivals']),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Occasion Chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: _occasions.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final occ = _occasions[index];
                  final isActive = occ == _selectedOccasion;
                  return GestureDetector(
                    onTap: () => _applyOccasion(occ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isActive
                            ? MavioColors.saffron
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: isActive
                              ? Colors.transparent
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color:
                                      MavioColors.saffron.withValues(alpha: 0.4),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        occ,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Trending Strip
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SectionHeader(
                      title: 'Trending this week',
                      meta: 'See all',
                      onMetaTap: () => _goHome(trending: true),
                      icon: const Icon(Icons.local_fire_department, size: 16, color: MavioColors.saffron),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: (feed.cards.isNotEmpty ? feed.cards.take(4).length : 4),
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        if (feed.cards.isEmpty) {
                          return _MiniCardPlaceholder(rank: index + 1);
                        }
                        final card = feed.cards[index];
                        return _MiniCard(
                          rank: index + 1,
                          text: card.tags.isNotEmpty ? card.tags.first : 'Trending',
                          likes: card.stats.likes,
                          accent: card.category.color,
                          mood: _moodForSlug(card.category.slug),
                          onTap: () {
                            final q = card.tags.isNotEmpty
                                ? card.tags.first
                                : card.category.name;
                            _goHome(searchQuery: q);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(
                    title: 'Trending searches',
                    meta: 'Tap to filter',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _trendingSearchTerms(feed.cards)
                        .map(
                          (t) => ActionChip(
                            label: Text(t),
                            labelStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: Colors.white.withValues(alpha: 0.08),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                            onPressed: () => _goHome(searchQuery: t),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),

          // Festival rail (Upcoming festivals)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: 'Upcoming festivals',
                    meta: feed.todayFestival == null ? null : '1 soon',
                  ),
                  const SizedBox(height: 12),
                  _FestivalRow(
                    daysUntil: 3,
                    telugu: feed.todayFestival?.teluguName ?? 'శుభాకాంక్షలు',
                    name: feed.todayFestival?.name ?? 'Festival wishes',
                    gradient: MavioGradients.festive,
                    onTap: () => _goHome(searchQuery: 'festival'),
                  ),
                  const SizedBox(height: 10),
                  _FestivalRow(
                    daysUntil: 7,
                    telugu: 'శుభోదయం',
                    name: 'Good Morning packs',
                    gradient: MavioGradients.brand,
                    onTap: () => _applyOccasion('Good Morning'),
                  ),
                  const SizedBox(height: 10),
                  _FestivalRow(
                    daysUntil: 12,
                    telugu: 'జన్మదిన శుభాకాంక్షలు',
                    name: 'Birthday wishes',
                    gradient: MavioGradients.c3,
                    onTap: () => _applyOccasion('Birthday'),
                  ),
                ],
              ),
            ),
          ),

          // Categories Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: _SectionHeader(
                title: 'Browse by category',
                meta: cats.isEmpty ? null : '${cats.length} categories',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.5, // width / height
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = cats[index];
                  return _CategoryTile(
                    title: cat.name,
                    subtitle: cat.slug.toUpperCase(),
                    emoji: cat.emoji,
                    color: cat.color,
                    onTap: () {
                      ref.read(feedProvider.notifier).filterByCategory(cat.id);
                      context.go('/home');
                    },
                  );
                },
                childCount: cats.length,
              ),
            ),
          ),

          // Suggestions List
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'Made for you'),
                  const SizedBox(height: 12),
                  _buildSuggestion('Morning quotes in తెలుగు', onTap: () {
                    _goHome(searchQuery: 'morning');
                  }),
                  _buildSuggestion('Pawan Kalyan dialogues', onTap: () {
                    _goHome(searchQuery: 'Pawan Kalyan');
                  }),
                  _buildSuggestion('Bhagavad Gita verses', onTap: () {
                    _goHome(searchQuery: 'Gita');
                  }),
                  _buildSuggestion('Friendship wishes', onTap: () {
                    _goHome(searchQuery: 'friendship');
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(String text, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: MavioColors.saffronDim,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 16,
                color: MavioColors.saffron,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right,
                size: 18, color: Colors.white.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }

  String _moodForSlug(String slug) {
    const moods = {
      'motivation': 'FIERCE',
      'cinema': 'EPIC',
      'film': 'EPIC',
      'spiritual': 'DIVINE',
      'devotional': 'DIVINE',
      'love': 'TENDER',
      'funny': 'VIBRANT',
      'humor': 'VIBRANT',
      'festivals': 'FESTIVE',
      'festival': 'FESTIVE',
      'quotes': 'WISE',
    };
    return moods[slug.toLowerCase()] ?? 'DAILY';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? meta;
  final Widget? icon;
  final VoidCallback? onMetaTap;

  const _SectionHeader({
    required this.title,
    this.meta,
    this.icon,
    this.onMetaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Baloo 2',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
        if (meta != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onMetaTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
              child: Text(
                meta!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: onMetaTap != null ? 0.75 : 0.55),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _IntentChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _IntentChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: MavioColors.saffron),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final int rank;
  final String text;
  final int likes;
  final Color accent;
  final String mood;
  final VoidCallback onTap;

  const _MiniCard({
    required this.rank,
    required this.text,
    required this.likes,
    required this.accent,
    required this.mood,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String fmt(int n) => n >= 1000
        ? '${(n / 1000).toStringAsFixed(1).replaceAll('.0', '')}K'
        : '$n';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          gradient: LinearGradient(
            begin: const Alignment(-0.4, -1),
            end: const Alignment(0.4, 1),
            colors: [
              accent.withValues(alpha: 0.75),
              accent.withValues(alpha: 0.35),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black26,
                      Colors.transparent,
                      Colors.black87
                    ],
                    stops: [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    color: Colors.black.withValues(alpha: 0.45),
                    child: Text(
                      '#$rank · $mood',
                      style: TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: accent,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 30,
              child: Text(
                text,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Noto Serif Telugu',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.15,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 8,
              child: Row(
                children: [
                  Icon(Icons.favorite, size: 10, color: accent),
                  const SizedBox(width: 4),
                  Text(
                    fmt(likes),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCardPlaceholder extends StatelessWidget {
  final int rank;
  const _MiniCardPlaceholder({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      alignment: Alignment.center,
      child: Text(
        '#$rank',
        style: TextStyle(
          fontFamily: 'Baloo 2',
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: Colors.white.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class _FestivalRow extends StatelessWidget {
  final int daysUntil;
  final String telugu;
  final String name;
  final Gradient gradient;
  final VoidCallback onTap;

  const _FestivalRow({
    required this.daysUntil,
    required this.telugu,
    required this.name,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$daysUntil',
                    style: const TextStyle(
                      fontFamily: 'Baloo 2',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    'DAYS',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    telugu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Noto Serif Telugu',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.95), color.withValues(alpha: 0.45)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              emoji,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.92),
                height: 1.1,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Baloo 2',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}