import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/app_fonts.dart';
import '../../../config/theme.dart';
import '../../../models/card_model.dart';
import '../../../providers/interactions_provider.dart';
import '../../../widgets/common/mavio_loader.dart';
import 'card_actions.dart';

class FeedCard extends ConsumerStatefulWidget {
  final CardModel card;
  final int index;
  const FeedCard({super.key, required this.card, required this.index});

  @override
  ConsumerState<FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends ConsumerState<FeedCard>
    with TickerProviderStateMixin {
  late final AnimationController _likeCtrl;
  late final Animation<double> _likeScale;
  late final Animation<double> _likeOpacity;

  late final AnimationController _breatheCtrl;
  late final Animation<double> _breatheAnim;

  late final AnimationController _revealCtrl;
  late final Animation<double> _revealScale;
  late final Animation<double> _revealFade;

  bool _showHeart = false;

  @override
  void initState() {
    super.initState();

    _likeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _likeScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.3, end: 1.3), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 45),
    ]).animate(CurvedAnimation(parent: _likeCtrl, curve: Curves.easeOut));
    _likeOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_likeCtrl);

    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
    _breatheAnim = Tween<double>(begin: 1.0, end: 1.042).animate(
      CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut),
    );

    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
    _revealScale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _revealCtrl,
          curve: const Interval(0.0, 1.0, curve: Curves.elasticOut)),
    );
    _revealFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _revealCtrl,
          curve: const Interval(0.0, 0.55, curve: Curves.easeOut)),
    );
  }

  @override
  void dispose() {
    _likeCtrl.dispose();
    _breatheCtrl.dispose();
    _revealCtrl.dispose();
    super.dispose();
  }

  Color get _cat {
    try {
      final hex = widget.card.category.colorHex.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return MavioColors.saffron;
    }
  }

  Color _lighten(Color c, double t) => Color.fromARGB(
        255,
        ((c.r * 255.0) + (255 - c.r * 255.0) * t).round().clamp(0, 255),
        ((c.g * 255.0) + (255 - c.g * 255.0) * t).round().clamp(0, 255),
        ((c.b * 255.0) + (255 - c.b * 255.0) * t).round().clamp(0, 255),
      );

  String get _moodLabel {
    const moods = {
      'motivation': 'FIERCE', 'cinema': 'EPIC', 'film': 'EPIC',
      'spiritual': 'DIVINE', 'devotional': 'DIVINE',
      'love': 'TENDER', 'funny': 'VIBRANT', 'humor': 'VIBRANT',
      'festivals': 'FESTIVE', 'festival': 'FESTIVE',
      'news': 'FRESH', 'status': 'BOLD', 'quotes': 'WISE',
    };
    return moods[widget.card.category.slug.toLowerCase()] ?? 'DAILY';
  }

  void _triggerLikeAnimation() {
    setState(() => _showHeart = true);
    _likeCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  Future<void> _onDoubleTap() async {
    HapticFeedback.mediumImpact();
    _triggerLikeAnimation();
    final isLiked = ref.read(likedCardsProvider).contains(widget.card.id);
    if (!isLiked) {
      if (!mounted) return;
      await ref.read(likedCardsProvider.notifier).like(widget.card.id);
      if (!mounted) return;
      await ref
          .read(interactionServiceProvider)
          .trackInteraction(widget.card.id, 'like');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = _cat;
    final accent = _lighten(cat, 0.38);
    final quote = widget.card.tags.isNotEmpty ? widget.card.tags.first : '';
    final langCode = widget.card.language.code;

    return AnimatedBuilder(
      animation: _revealCtrl,
      builder: (_, child) => Transform.scale(
        scale: _revealScale.value,
        child: Opacity(opacity: _revealFade.value, child: child),
      ),
      child: GestureDetector(
        onDoubleTap: _onDoubleTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Background with breathing ──────────────────────────────────
            _buildBackground(cat),

            // ── Geometry pattern ───────────────────────────────────────────
            CustomPaint(painter: _GeometryPainter(color: cat)),

            // ── Vignettes ──────────────────────────────────────────────────
            Positioned(
              top: 0, left: 0, right: 0,
              height: MediaQuery.of(context).size.height * 0.55,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0, left: 0, right: 0,
              height: MediaQuery.of(context).size.height * 0.75,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black12, Colors.black87],
                    stops: [0.0, 0.3, 1.0],
                  ),
                ),
              ),
            ),

            // ── Left progress rail ─────────────────────────────────────────
            Positioned(
              left: 8,
              top: MediaQuery.of(context).size.height * 0.38,
              bottom: MediaQuery.of(context).size.height * 0.38,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  heightFactor: 0.6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: cat,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [BoxShadow(color: cat.withValues(alpha: 0.66), blurRadius: 12)],
                    ),
                  ),
                ),
              ),
            ),

            // ── Top Meta ───────────────────────────────────────────────────
            Positioned(
              top: 172, left: 24, right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MoodBadge(label: _moodLabel, accent: cat),
                  const SizedBox(height: 10),
                  Text(
                    '${widget.card.category.name.toUpperCase()} · ${widget.card.category.name.toUpperCase()}',
                    style: TextStyle(
                      fontFamily: 'Baloo 2',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.75),
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),

            // ── Festival badge ─────────────────────────────────────────────
            if (widget.card.isFestival && widget.card.festival != null)
              Positioned(
                top: 120, left: 24,
                child: _FestivalBadge(name: widget.card.festival!.name),
              ),

            // ── Quote Text ─────────────────────────────────────────────────
            Positioned(
              left: 36, right: 88, bottom: 120,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (quote.isNotEmpty)
                    Text(
                      '“',
                      style: TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 80, height: 0.5,
                        color: accent.withValues(alpha: 0.35),
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (quote.isNotEmpty)
                    Text(
                      quote,
                      style: AppFonts.styleForLanguage(
                        languageCode: langCode,
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.22,
                      ).copyWith(
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 18, offset: Offset(0, 2))
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // ── Bottom Meta (Author) ───────────────────────────────────────
            Positioned(
              left: 36, right: 88, bottom: 28,
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [cat, accent],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text('M', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mavio Official', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text('mavio · daily', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.55))),
                    ],
                  ),
                ],
              ),
            ),

            // ── Right action rail ──────────────────────────────────────────
            Positioned(
              right: 14, bottom: 100,
              child: CardActions(
                card: widget.card,
                onLiked: _triggerLikeAnimation,
              ),
            ),

            // ── Double-tap heart ───────────────────────────────────────────
            if (_showHeart)
              _LikeOverlay(scale: _likeScale, opacity: _likeOpacity),

            // ── Swipe hint (first card only) ───────────────────────────────
            if (widget.index == 0)
              const Positioned(
                bottom: 72, left: 0, right: 0,
                child: _SwipeHint(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(Color cat) {
    if (widget.card.imageUrl.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(-0.3, -1),
            end: const Alignment(0.3, 1),
            colors: [const Color(0xFF0D0820), cat.withValues(alpha: 0.55)],
          ),
        ),
      );
    }
    return ClipRect(
      child: AnimatedBuilder(
        animation: _breatheAnim,
        builder: (_, child) =>
            Transform.scale(scale: _breatheAnim.value, child: child),
        child: CachedNetworkImage(
          imageUrl: widget.card.imageUrl,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          fadeInDuration: const Duration(milliseconds: 400),
          placeholder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(-0.3, -1),
                end: const Alignment(0.3, 1),
                colors: [const Color(0xFF0D0820), cat.withValues(alpha: 0.40)],
              ),
            ),
          ),
          errorWidget: (_, __, ___) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(-0.3, -1),
                end: const Alignment(0.3, 1),
                colors: [const Color(0xFF0D0820), cat.withValues(alpha: 0.55)],
              ),
            ),
            child: const Center(
              child: MavioLogoWidget(size: 64, showText: false),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Mood badge ────────────────────────────────────────────────────────────────
class _MoodBadge extends StatelessWidget {
  final String label;
  final Color accent;
  const _MoodBadge({required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5, height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent,
                  boxShadow: [BoxShadow(color: accent, blurRadius: 8)],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: accent,
                  fontFamily: 'Baloo 2',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Geometry overlay painter ──────────────────────────────────────────────────
class _GeometryPainter extends CustomPainter {
  final Color color;
  const _GeometryPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.038)
      ..strokeWidth = 0.35
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 12; i++) {
      final x = i * 62.0 - 90;
      canvas.drawLine(Offset(x, 0), Offset(x + 340, size.height), linePaint);
    }

    final diamondPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const positions = [
      Offset(80, 170), Offset(310, 290), Offset(165, 490),
      Offset(285, 630), Offset(105, 730), Offset(345, 790),
    ];
    for (final c in positions) {
      const r = 8.0;
      final path = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r, c.dy)
        ..close();
      canvas.drawPath(path, diamondPaint);
    }

    // Corner brackets
    final bracketPaint = Paint()
      ..color = color.withValues(alpha: 0.042)
      ..strokeWidth = 0.45
      ..style = PaintingStyle.stroke;
    const b = 26.0;
    const m = 20.0;
    // TL
    canvas.drawLine(const Offset(m, m), const Offset(m + b, m), bracketPaint);
    canvas.drawLine(const Offset(m, m), const Offset(m, m + b), bracketPaint);
    // TR
    canvas.drawLine(Offset(size.width - m, m),
        Offset(size.width - m - b, m), bracketPaint);
    canvas.drawLine(Offset(size.width - m, m),
        Offset(size.width - m, m + b), bracketPaint);
    // BL
    canvas.drawLine(Offset(m, size.height - m),
        Offset(m + b, size.height - m), bracketPaint);
    canvas.drawLine(Offset(m, size.height - m),
        Offset(m, size.height - m - b), bracketPaint);
    // BR
    canvas.drawLine(Offset(size.width - m, size.height - m),
        Offset(size.width - m - b, size.height - m), bracketPaint);
    canvas.drawLine(Offset(size.width - m, size.height - m),
        Offset(size.width - m, size.height - m - b), bracketPaint);
  }

  @override
  bool shouldRepaint(_GeometryPainter old) => old.color != color;
}

// ── Festival badge ────────────────────────────────────────────────────────────
class _FestivalBadge extends StatelessWidget {
  final String name;
  const _FestivalBadge({required this.name});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6, height: 6,
                decoration: const BoxDecoration(
                    color: MavioColors.gold, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                'Today · $name',
                style: const TextStyle(
                  fontSize: 10, color: Colors.white,
                  fontWeight: FontWeight.w700, letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Like overlay ──────────────────────────────────────────────────────────────
class _LikeOverlay extends StatelessWidget {
  final Animation<double> scale;
  final Animation<double> opacity;
  const _LikeOverlay({required this.scale, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: scale,
        builder: (_, child) => Transform.scale(
          scale: scale.value,
          child: FadeTransition(opacity: opacity, child: child),
        ),
        child: const Icon(Icons.favorite, color: Colors.white, size: 110),
      ),
    );
  }
}

// ── Swipe hint ────────────────────────────────────────────────────────────────
class _SwipeHint extends StatefulWidget {
  const _SwipeHint();
  @override
  State<_SwipeHint> createState() => _SwipeHintState();
}

class _SwipeHintState extends State<_SwipeHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.0, end: -10.0).animate(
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
          Icon(Icons.keyboard_arrow_up,
              color: Colors.white.withValues(alpha: 0.22), size: 16),
          const SizedBox(height: 3),
          Text(
            'SWIPE',
            style: TextStyle(
              fontSize: 8, fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.18),
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }
}
