import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/downloads_provider.dart';
import '../../widgets/common/empty_state.dart';
import 'downloads_viewer_screen.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(downloadsProvider.notifier).loadDownloads();
    });
  }

  List<DownloadEntry> _filteredEntries(List<DownloadEntry> all) {
    final now = DateTime.now();
    switch (_tabIndex) {
      case 1:
        return all
            .where((e) =>
                e.downloadedAt.day == now.day &&
                e.downloadedAt.month == now.month &&
                e.downloadedAt.year == now.year)
            .toList();
      case 2:
        final weekAgo = now.subtract(const Duration(days: 7));
        return all.where((e) => e.downloadedAt.isAfter(weekAgo)).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloads = ref.watch(downloadsProvider);
    final filtered = _filteredEntries(downloads);

    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Column(
        children: [
          // Header
          SafeArea(
            bottom: false,
            child: Container(
              color: const Color(0xF50A0714),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'My Downloads',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: MavioColors.glass,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: MavioColors.glassBorder),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: ['All', 'Today', 'This Week']
                          .asMap()
                          .entries
                          .map((e) {
                        final active = _tabIndex == e.key;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _tabIndex = e.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8),
                              decoration: BoxDecoration(
                                gradient:
                                    active ? MavioGradients.brand : null,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                e.value,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: active
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: active
                                      ? Colors.white
                                      : MavioColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          Expanded(
            child: filtered.isEmpty
                ? const _EmptyState()
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 9,
                      crossAxisSpacing: 9,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final entry = filtered[i];
                      return _DownloadTile(
                        entry: entry,
                        onTap: () {
                          final all = ref.read(downloadsProvider);
                          final idx = all
                              .indexWhere((e) => e.card.id == entry.card.id);
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => DownloadsViewerScreen(
                              cards: all.map((e) => e.card).toList(),
                              initialIndex: idx >= 0 ? idx : 0,
                            ),
                          ));
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _DownloadTile extends ConsumerWidget {
  final DownloadEntry entry;
  final VoidCallback? onTap;
  const _DownloadTile({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = entry.card;
    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _confirmDelete(context, ref),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: card.imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: MavioColors.inkCard,
                child: Center(
                  child: Text(card.category.emoji,
                      style: const TextStyle(fontSize: 32)),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xE0000000), Colors.transparent],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.category.name,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      DateFormat('MMM d, h:mm a').format(entry.downloadedAt),
                      style: const TextStyle(
                        fontSize: 9,
                        color: MavioColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: MavioColors.inkSurf,
        title: const Text('Remove download?',
            style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: MavioColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove',
                style: TextStyle(color: Color(0xFFCF6679))),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(downloadsProvider.notifier).removeDownload(entry.card.id);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const MavioEmptyState(
      emoji: '📥',
      title: 'No downloads yet',
      subtitle: 'Save cards from your feed to\naccess them offline',
    );
  }
}
