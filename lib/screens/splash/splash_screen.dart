import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/supabase_config.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/user_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  double _progress = 0.0;
  Timer? _timer;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _startProgress();
  }

  void _startProgress() {
    _timer = Timer.periodic(const Duration(milliseconds: 90), (timer) {
      if (!mounted) return;
      setState(() {
        _progress += 4 + _random.nextDouble() * 6;
        if (_progress >= 100) {
          _progress = 100;
          timer.cancel();
          Future.delayed(const Duration(milliseconds: 400), _onDone);
        }
      });
    });
  }

  Future<void> _onDone() async {
    if (!mounted) return;

    final preview = ref.read(previewModeProvider);
    final session = supabase.auth.currentSession;

    if (session != null) {
      await ref.read(userProfileProvider.notifier).loadProfile();
      if (!mounted) return;
      final profile = ref.read(userProfileProvider).profile;
      if (profile != null && profile.isOnboarded) {
        context.go('/home');
      } else {
        context.go('/language');
      }
      return;
    }

    if (preview) {
      context.go('/home');
      return;
    }

    context.go('/login');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 0.7,
            colors: [Color(0xFF2A1208), MavioColors.inkDeep],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseScale.value,
                  child: Opacity(
                    opacity: _pulseOpacity.value,
                    child: Container(
                      width: 500,
                      height: 500,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            MavioColors.saffron.withValues(alpha: 0.2),
                            Colors.transparent
                          ],
                          stops: const [0.0, 0.6],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: MavioGradients.brand,
                    boxShadow: [
                      BoxShadow(
                          color: MavioColors.saffron.withValues(alpha: 0.47),
                          blurRadius: 60,
                          offset: const Offset(0, 20)),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text('m',
                      style: TextStyle(
                          fontFamily: 'Baloo 2',
                          fontSize: 60,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1)),
                ),
                const SizedBox(height: 24),
                const Text('mavio',
                    style: TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -1)),
                const SizedBox(height: 6),
                Text('ప్రతి రోజు · మీ భాషలో',
                    style: TextStyle(
                        fontFamily: 'Noto Serif Telugu',
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500)),
              ],
            ),
            Positioned(
              bottom: 80,
              left: 60,
              right: 60,
              child: Column(
                children: [
                  Container(
                    height: 3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2)),
                    alignment: Alignment.centerLeft,
                    child: LayoutBuilder(
                      builder: (_, c) => AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        height: 3,
                        width: c.maxWidth * (_progress / 100),
                        decoration: BoxDecoration(
                          gradient: MavioGradients.brand,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('MADE IN HYDERABAD',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.4),
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
