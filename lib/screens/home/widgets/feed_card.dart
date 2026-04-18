import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../config/theme.dart';
import '../../../models/card_model.dart';
import '../../../widgets/common/mavio_loader.dart';
import '../../../widgets/common/pattern_overlay.dart';
import 'card_actions.dart';

class FeedCard extends StatelessWidget {
  final CardModel card;
  final int index;

  const FeedCard({super.key, required this.card, required this.index});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image
        CachedNetworkImage(
          imageUrl: card.imageUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Shimmer.fromColors(
            baseColor: MavioColors.inkCard,
            highlightColor: MavioColors.inkSurf,
            child: Container(color: MavioColors.inkCard),
          ),
          errorWidget: (_, __, ___) => Container(
            decoration: BoxDecoration(
              gradient: _gradientForCategory(card.category.colorHex),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MavioLogoWidget(size: 64),
                  const SizedBox(height: 12),
                  Text(
                    card.category.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ],
              ),
            ),
          ),
        ),

        // When no network image — show text content over gradient
        if (card.imageUrl.isEmpty)
          Container(
            decoration: BoxDecoration(
              gradient: _gradientForCategory(card.category.colorHex),
            ),
            child: Stack(
              children: [
                const PatternOverlay(opacity: 0.045),
                _buildTextContent(),
              ],
            ),
          ),

        // Bottom gradient overlay
        const Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 300,
          child: _BottomGradient(),
        ),

        // Festival badge
        if (card.isFestival && card.festival != null)
          Positioned(
            top: 80,
            left: 16,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: MavioColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Today · ${card.festival!.name}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Category tag top-center
        Positioned(
          top: 80,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18)),
              ),
              child: Text(
                '${card.category.emoji}  ${card.category.name.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ),

        // Watermark
        Positioned(
          bottom: 108,
          right: 72,
          child: Text(
            'mavio',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.12),
              fontStyle: FontStyle.italic,
              letterSpacing: 1,
            ),
          ),
        ),

        // Right action rail
        Positioned(
          right: 14,
          bottom: 115,
          child: CardActions(card: card),
        ),

        // Bottom author strip
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _BottomStrip(card: card),
        ),

        // Scroll hint (first card only)
        if (index == 0)
          const Positioned(
            bottom: 75,
            left: 0,
            right: 0,
            child: _ScrollHint(),
          ),
      ],
    );
  }

  Widget _buildTextContent() {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 90, 80, 110),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 1.5,
              decoration: BoxDecoration(
                gradient: MavioGradients.brand,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            if (card.tags.isNotEmpty)
              Text(
                '"${card.tags.first}"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.75,
                ),
              ),
          ],
        ),
      ),
    );
  }

  LinearGradient _gradientForCategory(String colorHex) {
    try {
      final hex = colorHex.replaceAll('#', '');
      final catColor = Color(int.parse('FF$hex', radix: 16));
      return LinearGradient(
        begin: const Alignment(-0.3, -1),
        end: const Alignment(0.3, 1),
        colors: [MavioColors.cardBg, catColor],
      );
    } catch (_) {
      return MavioGradients.c1;
    }
  }
}

class _BottomGradient extends StatelessWidget {
  const _BottomGradient();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xD0000000), Colors.transparent],
        ),
      ),
    );
  }
}

class _BottomStrip extends StatelessWidget {
  final CardModel card;
  const _BottomStrip({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xD2000000), Colors.transparent],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: MavioGradients.brand,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text('M',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Mavio Official',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
                Text(
                  '${card.category.name} · ${card.language.name}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Text(
              'Follow',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScrollHint extends StatefulWidget {
  const _ScrollHint();

  @override
  State<_ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<_ScrollHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, _anim.value), child: child),
      child: Column(
        children: [
          Text(
            'SCROLL UP',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.30),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Icon(
            Icons.keyboard_arrow_up,
            color: Colors.white.withValues(alpha: 0.30),
            size: 16,
          ),
        ],
      ),
    );
  }
}
