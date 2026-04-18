import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../config/theme.dart';
import '../../../models/card_model.dart';
import '../../../providers/downloads_provider.dart';
import '../../../providers/interactions_provider.dart';

class CardActions extends ConsumerStatefulWidget {
  final CardModel card;

  const CardActions({super.key, required this.card});

  @override
  ConsumerState<CardActions> createState() => _CardActionsState();
}

class _CardActionsState extends ConsumerState<CardActions>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartCtrl;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.5), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.5, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
    ]).animate(_heartCtrl);
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    super.dispose();
  }

  bool get _isLiked =>
      ref.watch(likedCardsProvider).contains(widget.card.id);

  Future<void> _toggleLike() async {
    final liked = _isLiked;
    if (liked) {
      await ref.read(likedCardsProvider.notifier).unlike(widget.card.id);
    } else {
      await ref.read(likedCardsProvider.notifier).like(widget.card.id);
    }
    _heartCtrl.forward(from: 0);
    final action = liked ? 'unlike' : 'like';
    await ref
        .read(interactionServiceProvider)
        .trackInteraction(widget.card.id, action);
  }

  Future<void> _share() async {
    await ref
        .read(interactionServiceProvider)
        .trackInteraction(widget.card.id, 'share');
    try {
      final bytes = await http.get(Uri.parse(widget.card.imageUrl));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/mavio_share.jpg');
      await file.writeAsBytes(bytes.bodyBytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Shared from Mavio',
      );
    } catch (_) {
      await Share.share(widget.card.imageUrl);
    }
  }

  Future<void> _download() async {
    await ref
        .read(interactionServiceProvider)
        .trackInteraction(widget.card.id, 'download');
    try {
      final res = await http.get(Uri.parse(widget.card.imageUrl));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/mavio_${widget.card.id}.jpg');
      await file.writeAsBytes(res.bodyBytes);
      await Gal.putImage(file.path);
      await ref.read(downloadsProvider.notifier).addDownload(widget.card);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to gallery!'),
            backgroundColor: MavioColors.saffron,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download failed'),
            backgroundColor: Color(0xFFCF6679),
          ),
        );
      }
    }
  }

  Future<void> _edit() async {
    await ref
        .read(interactionServiceProvider)
        .trackInteraction(widget.card.id, 'edit');
    if (mounted) context.push('/edit', extra: widget.card);
  }

  @override
  Widget build(BuildContext context) {
    final liked = _isLiked;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionBtn(
          icon: AnimatedBuilder(
            animation: _heartScale,
            builder: (_, child) =>
                Transform.scale(scale: _heartScale.value, child: child),
            child: Icon(
              liked ? Icons.favorite : Icons.favorite_border,
              color: liked ? const Color(0xFFFF3B5C) : Colors.white,
              size: 22,
            ),
          ),
          label: liked ? 'Liked' : 'Like',
          active: liked,
          onTap: _toggleLike,
        ),
        const SizedBox(height: 20),
        _ActionBtn(
          icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
          label: 'Share',
          onTap: _share,
        ),
        const SizedBox(height: 20),
        _ActionBtn(
          icon: const Icon(Icons.download_outlined,
              color: Colors.white, size: 20),
          label: 'Save',
          onTap: _download,
        ),
        const SizedBox(height: 20),
        _ActionBtn(
          icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
          label: 'Edit',
          onTap: _edit,
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: active
                  ? MavioColors.saffron.withValues(alpha: 0.25)
                  : Colors.black.withValues(alpha: 0.32),
              border: Border.all(
                color: active
                    ? MavioColors.saffron.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.12),
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: active
                  ? [
                      BoxShadow(
                          color: MavioColors.saffron.withValues(alpha: 0.35),
                          blurRadius: 20)
                    ]
                  : null,
            ),
            child: Center(child: icon),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: MavioColors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
