import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/category_model.dart';
import '../../providers/categories_provider.dart';
import '../../providers/feed_provider.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static const _occasions = [
    ('🎂 Birthday', 'birthday'),
    ('💍 Wedding', 'wedding'),
    ('🌅 Good Morning', 'good morning'),
    ('🌙 Good Night', 'good night'),
    ('🎓 Graduation', 'graduation'),
    ('💐 Anniversary', 'anniversary'),
    ('🏆 Success', 'success'),
    ('❤️ Love', 'love'),
    ('🕉️ Devotional', 'devotional'),
    ('😄 Funny', 'funny'),
    ('💪 Motivation', 'motivation'),
    ('🤝 Friendship', 'friendship'),
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() => _query = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _navigateWithCategory(String? categoryId) {
    ref.read(feedProvider.notifier).filterByCategory(categoryId);
    context.go('/home');
  }

  void _navigateWithOccasion(String occasion) {
    ref.read(feedProvider.notifier).filterByOccasion(occasion);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Column(
        children: [
          // Header
          Container(
            color: const Color(0xF50A0714),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explore',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: MavioColors.glass,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MavioColors.glassBorder),
                      ),
                      child: Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 14),
                            child: Icon(Icons.search,
                                color: MavioColors.textMuted, size: 18),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              autofocus: false,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13),
                              decoration: const InputDecoration(
                                hintText:
                                    'Search quotes, wishes, festivals...',
                                hintStyle: TextStyle(
                                    color: MavioColors.textMuted,
                                    fontSize: 13),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 13),
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchCtrl.clear();
                                FocusScope.of(context).unfocus();
                              },
                              child: const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Icon(Icons.close,
                                    size: 16, color: MavioColors.textMuted),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  // Tab bar
                  const TabBar(
                    tabs: [
                      Tab(text: 'Categories'),
                      Tab(text: 'Trending'),
                    ],
                  ),

                  Expanded(
                    child: TabBarView(
                      children: [
                        // Categories tab
                        catsAsync.when(
                          loading: () => const Center(
                              child: CircularProgressIndicator(
                                  color: MavioColors.saffron)),
                          error: (e, _) => Center(
                              child: Text('Error: $e',
                                  style: const TextStyle(
                                      color: MavioColors.textSecondary))),
                          data: (cats) => _DefaultContent(
                            occasions: _occasions,
                            categories: cats,
                            onOccasionTap: _navigateWithOccasion,
                            onCategoryTap: (cat) => _navigateWithCategory(cat.id),
                          ),
                        ),

                        // Trending tab
                        GestureDetector(
                          onTap: () => ref.read(feedProvider.notifier).filterByTrending(),
                          child: const Center(
                            child: Text(
                              'Trending Content',
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ),
                      ],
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

class _DefaultContent extends StatelessWidget {
  final List<(String, String)> occasions;
  final List<CategoryModel> categories;
  final void Function(String keyword) onOccasionTap;
  final void Function(CategoryModel cat) onCategoryTap;

  const _DefaultContent({
    required this.occasions,
    required this.categories,
    required this.onOccasionTap,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        const Text(
          'Occasions',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: occasions
              .map((o) => _OccasionChip(
                    label: o.$1,
                    onTap: () => onOccasionTap(o.$2),
                  ))
              .toList(),
        ),
        const SizedBox(height: 22),
        const Text(
          'Browse Categories',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2),
        ),
        const SizedBox(height: 12),
        _CategoryGrid(categories: categories, onTap: onCategoryTap),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final void Function(CategoryModel cat) onTap;

  const _CategoryGrid({required this.categories, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 9,
        crossAxisSpacing: 9,
        childAspectRatio: 1.5,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final cat = categories[i];
        return GestureDetector(
          onTap: () => onTap(cat),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            decoration: BoxDecoration(
              color: cat.color.withValues(alpha: 0.08),
              border: Border.all(color: cat.color.withValues(alpha: 0.22)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(cat.emoji, style: const TextStyle(fontSize: 26)),
                Text(
                  cat.name,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OccasionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OccasionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: MavioColors.glass,
          border: Border.all(color: MavioColors.glassBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
              fontSize: 12, color: MavioColors.textSecondary),
        ),
      ),
    );
  }
}
