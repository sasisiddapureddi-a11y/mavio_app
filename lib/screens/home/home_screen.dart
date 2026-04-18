import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/feed_provider.dart';
import '../../providers/interactions_provider.dart';
import '../../widgets/common/mavio_loader.dart';
import 'widgets/category_tabs.dart';
import 'widgets/feed_card.dart';
import 'widgets/festival_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedProvider.notifier).loadFeed();
      ref.read(likedCardsProvider.notifier).loadLikedCards();
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    final cards = ref.read(feedProvider).cards;
    if (index < cards.length) {
      ref
          .read(interactionServiceProvider)
          .trackInteraction(cards[index].id, 'view');
    }
    if (index >= cards.length - 3) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _NotificationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          _buildFeed(),
          Positioned(
            top: 0, left: 0, right: 0,
            child: _buildHeader(context),
          ),
          Positioned(
            right: 5, top: 0, bottom: 0,
            child: Center(child: _buildProgressRail()),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    final state = ref.watch(feedProvider);

    if (state.isLoading && state.cards.isEmpty) {
      return _ShimmerFeed();
    }

    if (!state.isLoading && state.cards.isEmpty && state.error != null) {
      return _ErrorFeed(onRetry: () => ref.read(feedProvider.notifier).loadFeed());
    }

    final hasFestival = state.todayFestival != null;
    final totalItems = (hasFestival ? 1 : 0) + state.cards.length;

    if (totalItems == 0) return _EmptyFeed();

    return PageView.builder(
      controller: _pageCtrl,
      scrollDirection: Axis.vertical,
      onPageChanged: _onPageChanged,
      itemCount: totalItems,
      itemBuilder: (_, i) {
        if (hasFestival && i == 0) {
          return FestivalBanner(festival: state.todayFestival!);
        }
        final cardIdx = hasFestival ? i - 1 : i;
        if (cardIdx >= state.cards.length) return _LoadingCard();
        return FeedCard(
            card: state.cards[cardIdx], index: cardIdx);
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF7080412), Colors.transparent],
          stops: [0.55, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const MavioLogoWidget(size: 30, showText: true),
                  const Spacer(),
                  _HeaderBtn(
                    icon: Icons.search,
                    onTap: () => context.go('/home/explore'),
                  ),
                  const SizedBox(width: 8),
                  _NotificationBtn(
                      onTap: () => _showNotifications(context)),
                ],
              ),
              const SizedBox(height: 10),
              const CategoryTabs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRail() {
    final count = ref.watch(feedProvider).cards.length;
    if (count == 0) return const SizedBox();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count.clamp(0, 10), (i) {
        final active = i == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 3,
          height: active ? 24 : 5,
          margin: const EdgeInsets.symmetric(vertical: 2.5),
          decoration: BoxDecoration(
            color: active
                ? MavioColors.saffron
                : Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// ── Notification bottom sheet ─────────────────────────────────────────────
class _NotificationSheet extends ConsumerStatefulWidget {
  const _NotificationSheet();

  @override
  ConsumerState<_NotificationSheet> createState() =>
      _NotificationSheetState();
}

class _NotifData {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  bool unread;

  _NotifData({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.unread,
  });
}

class _NotificationSheetState extends ConsumerState<_NotificationSheet> {
  late final List<_NotifData> _items = [
    _NotifData(
      icon: Icons.celebration_outlined,
      color: const Color(0xFFFF6B00),
      title: 'Festival content is live!',
      subtitle: 'New cards added for today\'s celebration.',
      time: 'Just now',
      unread: true,
    ),
    _NotifData(
      icon: Icons.auto_awesome_outlined,
      color: const Color(0xFFFFB800),
      title: 'Trending in your language',
      subtitle: 'Top quotes trending in Telugu this week.',
      time: '2h ago',
      unread: true,
    ),
    _NotifData(
      icon: Icons.download_done_outlined,
      color: const Color(0xFF4CAF50),
      title: 'Your download is ready',
      subtitle: 'The card you saved is in your downloads.',
      time: 'Yesterday',
      unread: false,
    ),
    _NotifData(
      icon: Icons.favorite_outline,
      color: const Color(0xFFE91E63),
      title: 'New content in Motivation',
      subtitle: '12 new cards added to your favourite category.',
      time: '2 days ago',
      unread: false,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item.unread = false;
      }
    });
    ref.read(hasUnreadNotificationsProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final anyUnread = _items.any((i) => i.unread);
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.85,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF13102A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: MavioColors.glassBorder),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (anyUnread)
                    GestureDetector(
                      onTap: _markAllRead,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: MavioColors.saffronDim,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            color: MavioColors.saffron,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                itemCount: _items.length,
                itemBuilder: (_, i) {
                  final item = _items[i];
                  return _NotifItem(
                    icon: item.icon,
                    color: item.color,
                    title: item.title,
                    subtitle: item.subtitle,
                    time: item.time,
                    unread: item.unread,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  final bool unread;

  const _NotifItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unread
            ? MavioColors.saffron.withValues(alpha: 0.05)
            : MavioColors.glass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unread
              ? MavioColors.saffron.withValues(alpha: 0.18)
              : MavioColors.glassBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: MavioColors.saffron,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                      color: MavioColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: const TextStyle(
                      color: MavioColors.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header widgets ────────────────────────────────────────────────────────
class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: MavioColors.glass,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: MavioColors.glassBorder),
        ),
        child: Icon(icon, size: 18, color: MavioColors.textSecondary),
      ),
    );
  }
}

class _NotificationBtn extends ConsumerWidget {
  final VoidCallback onTap;
  const _NotificationBtn({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(hasUnreadNotificationsProvider);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: MavioColors.glass,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: MavioColors.glassBorder),
            ),
            child: const Icon(Icons.notifications_outlined,
                size: 18, color: MavioColors.textSecondary),
          ),
          if (hasUnread)
            Positioned(
              top: 6, right: 6,
              child: Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  color: MavioColors.saffron,
                  shape: BoxShape.circle,
                  border: Border.all(color: MavioColors.inkDeep, width: 1.5),
                ),
              ),
            ),
        ],
      ),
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

class _LoadingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
        child: CircularProgressIndicator(color: MavioColors.saffron));
  }
}

class _EmptyFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, size: 64, color: MavioColors.textMuted),
          SizedBox(height: 16),
          Text('No content yet',
              style: TextStyle(
                  color: MavioColors.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('Check back soon for new cards',
              style: TextStyle(
                  color: MavioColors.textMuted, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ErrorFeed extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorFeed({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded,
              size: 56, color: MavioColors.textMuted),
          const SizedBox(height: 16),
          const Text('Couldn\'t load content',
              style: TextStyle(
                  color: MavioColors.textSecondary, fontSize: 16)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                gradient: MavioGradients.brand,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Try again',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
