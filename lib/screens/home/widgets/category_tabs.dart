import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../models/category_model.dart';
import '../../../providers/categories_provider.dart';
import '../../../providers/feed_provider.dart';

class CategoryTabs extends ConsumerStatefulWidget {
  final VoidCallback? onTabChanged;
  const CategoryTabs({super.key, this.onTabChanged});

  @override
  ConsumerState<CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends ConsumerState<CategoryTabs> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final feed = ref.watch(feedProvider);
    final staticTabs = ['For You', 'Trending'];

    return catsAsync.when(
      loading: () => _buildTabRow(staticTabs, [], feed),
      error: (_, __) => _buildTabRow(staticTabs, [], feed),
      data: (cats) => _buildTabRow(staticTabs, cats, feed),
    );
  }

  Widget _buildTabRow(List<String> statics, List<CategoryModel> cats, FeedState feed) {
    final totalTabs = statics.length + cats.length;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        controller: _scrollCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: totalTabs,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final bool isActive;
          if (i == 0) {
            isActive = feed.activeCategoryId == null && !feed.isTrending;
          } else if (i == 1) {
            isActive = feed.isTrending;
          } else {
            isActive = i >= statics.length &&
                feed.activeCategoryId == cats[i - statics.length].id;
          }
          final label = i < statics.length
              ? statics[i]
              : cats[i - statics.length].name;
          return GestureDetector(
            onTap: () {
              if (i == 0) {
                ref.read(feedProvider.notifier).filterByCategory(null);
              } else if (i == 1) {
                ref.read(feedProvider.notifier).filterByTrending();
              } else if (i >= statics.length) {
                final cat = cats[i - statics.length];
                ref.read(feedProvider.notifier).filterByCategory(cat.id);
              }
              widget.onTabChanged?.call();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.95)
                    : Colors.black.withValues(alpha: 0.35),
                border: Border.all(
                  color: isActive
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.15),
                ),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? MavioColors.inkDeep : Colors.white,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
