import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/supabase_config.dart';
import '../../config/theme.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/mavio_loader.dart';
import '../../widgets/common/pattern_overlay.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _barAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    _scaleAnim = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
          parent: _ctrl,
          curve: const Interval(0.0, 0.5, curve: Curves.elasticOut)),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _ctrl,
          curve: const Interval(0.25, 0.65, curve: Curves.easeOut)),
    );
    _barAnim = Tween<double>(begin: 0.0, end: 0.68).animate(
      CurvedAnimation(
          parent: _ctrl,
          curve: const Interval(0.25, 1.0, curve: Curves.easeInOut)),
    );

    // Minimum splash duration + auth check.
    Future.delayed(const Duration(milliseconds: 2200), _navigate);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    if (!mounted) return;
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        if (mounted) context.go('/login');
        return;
      }
      await ref.read(userProfileProvider.notifier).loadProfile();
      if (!mounted) return;
      final profile = ref.read(userProfileProvider);
      if (profile == null || !profile.isOnboarded) {
        context.go('/language');
      } else {
        context.go('/home');
      }
    } catch (_) {
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          const PatternOverlay(),
          const AmbientOrb(
            top: -80,
            right: -60,
            size: 260,
            color: Color(0x21FF6B00),
          ),
          const AmbientOrb(
            bottom: 80,
            left: -60,
            size: 200,
            color: Color(0x335A32A0),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnim,
                  builder: (_, child) =>
                      Transform.scale(scale: _scaleAnim.value, child: child),
                  child: const MavioLogoWidget(size: 88),
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    children: [
                      const Text(
                        'Mavio',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -1.5,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            MavioGradients.brand.createShader(
                          Rect.fromLTWH(0, 0,
                              bounds.width == 0 ? 1 : bounds.width,
                              bounds.height == 0 ? 1 : bounds.height),
                        ),
                        child: const Text(
                          'మావియో • Your Content, Your Language',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 56,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 96),
                  child: AnimatedBuilder(
                    animation: _barAnim,
                    builder: (_, __) => Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _barAnim.value,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: MavioGradients.brand,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const _PulsingText('LOADING'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingText extends StatefulWidget {
  final String text;
  const _PulsingText(this.text);

  @override
  State<_PulsingText> createState() => _PulsingTextState();
}

class _PulsingTextState extends State<_PulsingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 1.0, end: 0.45).animate(_ctrl);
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
      builder: (_, child) => Opacity(opacity: _anim.value, child: child),
      child: Text(
        widget.text,
        style: const TextStyle(
          fontSize: 11,
          color: MavioColors.textMuted,
          letterSpacing: 0.88,
        ),
      ),
    );
  }
}
