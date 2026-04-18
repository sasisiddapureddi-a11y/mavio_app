import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  int get _currentIndex {
    if (location.startsWith('/home/explore')) return 1;
    if (location.startsWith('/home/downloads')) return 2;
    if (location.startsWith('/home/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          child,
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomNav(currentIndex: _currentIndex),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  static const _tabs = [
    _Tab(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
        label: 'Home', route: '/home'),
    _Tab(icon: Icons.explore_outlined, activeIcon: Icons.explore,
        label: 'Explore', route: '/home/explore'),
    _Tab(icon: Icons.download_outlined, activeIcon: Icons.download_rounded,
        label: 'Downloads', route: '/home/downloads'),
    _Tab(icon: Icons.person_outline, activeIcon: Icons.person_rounded,
        label: 'Profile', route: '/home/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFB04020C), Colors.transparent],
          stops: [0.65, 1.0],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabs.length, (i) {
              final tab = _tabs[i];
              final active = currentIndex == i;
              return GestureDetector(
                onTap: () => context.go(tab.route),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 30,
                        decoration: BoxDecoration(
                          color: active
                              ? MavioColors.saffronDim
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          active ? tab.activeIcon : tab.icon,
                          color: active
                              ? MavioColors.saffron
                              : Colors.white.withValues(alpha: 0.35),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w400,
                          color: active
                              ? MavioColors.saffron
                              : Colors.white.withValues(alpha: 0.30),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  const _Tab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
