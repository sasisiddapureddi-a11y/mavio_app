import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../models/category_model.dart';
import '../../../providers/categories_provider.dart';
import '../../../providers/feed_provider.dart';

class CategoryTabs extends ConsumerStatefulWidget {
  const CategoryTabs({super.key});

  @override
  ConsumerState<CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends ConsumerState<CategoryTabs> {
  int _activeIndex = 0;
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final staticTabs = ['For You', 'Trending'];

    return catsAsync.when(
      loading: () => _buildTabRow(staticTabs, []),
      error: (_, __) => _buildTabRow(staticTabs, []),
      data: (cats) => _buildTabRow(staticTabs, cats),
    );
  }

  Widget _buildTabRow(List<String> statics, List<CategoryModel> cats) {
    final totalTabs = statics.length + cats.length;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        controller: _scrollCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: totalTabs,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final isActive = i == _activeIndex;
          final label = i < statics.length
              ? statics[i]
              : cats[i - statics.length].name;
          return GestureDetector(
            onTap: () {
              setState(() => _activeIndex = i);
              if (i == 0) {
                ref.read(feedProvider.notifier).filterByCategory(null);
              } else if (i == 1) {
                ref.read(feedProvider.notifier).filterByTrending();
              } else if (i >= statics.length) {
                final cat = cats[i - statics.length];
                ref.read(feedProvider.notifier).filterByCategory(cat.id);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: isActive ? MavioGradients.brand : null,
                color: isActive ? null : MavioColors.glass,
                border: Border.all(
                  color: isActive
                      ? Colors.transparent
                      : MavioColors.glassBorder,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: isActive
                    ? [
                        const BoxShadow(
                            color: Color(0x52FF6B00), blurRadius: 16)
                      ]
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                  color: isActive ? Colors.white : MavioColors.textSecondary,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
