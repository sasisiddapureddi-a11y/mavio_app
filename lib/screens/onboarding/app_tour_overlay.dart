import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';

class AppTourOverlay extends StatefulWidget {
  final VoidCallback onDismiss;
  const AppTourOverlay({super.key, required this.onDismiss});

  @override
  State<AppTourOverlay> createState() => _AppTourOverlayState();
}

class _AppTourOverlayState extends State<AppTourOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  int _step = 0;

  static const _steps = [
    _TourStep(
      emoji: '👆',
      title: 'Swipe to explore',
      body: 'Swipe up to see the next card.\nSwipe down to go back.',
    ),
    _TourStep(
      emoji: '❤️',
      title: 'Double-tap to like',
      body: 'Double-tap anywhere on a card\nto like it instantly.',
    ),
    _TourStep(
      emoji: '📥',
      title: 'Save & share',
      body: 'Use the action buttons on the right\nto save, share, or edit cards.',
    ),
    _TourStep(
      emoji: '🎯',
      title: 'Explore categories',
      body: 'Browse occasions, categories, and\ntrending content in Explore.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < _steps.length - 1) {
      setState(() => _step++);
    } else {
      await _dismiss();
    }
  }

  Future<void> _dismiss() async {
    final box = await Hive.openBox(AppConstants.settingsBox);
    await box.put(AppConstants.appTourShownKey, true);
    await _ctrl.reverse();
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_step];
    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: Colors.black.withValues(alpha: 0.80),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(step.emoji,
                          style: const TextStyle(fontSize: 60)),
                      const SizedBox(height: 24),
                      Text(
                        step.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        step.body,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.70),
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 36),
                      _StepDots(count: _steps.length, active: _step),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _next,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 48, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: MavioGradients.brand,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _step < _steps.length - 1 ? 'Next' : 'Get Started',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 20,
                child: GestureDetector(
                  onTap: _dismiss,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourStep {
  final String emoji;
  final String title;
  final String body;
  const _TourStep(
      {required this.emoji, required this.title, required this.body});
}

class _StepDots extends StatelessWidget {
  final int count;
  final int active;
  const _StepDots({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: i == active ? 22 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: i == active
                ? MavioColors.saffron
                : Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
