import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/categories_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/mavio_button.dart';
import '../../widgets/common/pattern_overlay.dart';

class InterestsScreen extends ConsumerStatefulWidget {
  final bool fromSettings;
  const InterestsScreen({super.key, this.fromSettings = false});

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  final Set<String> _selected = {};
  bool _saving = false;

  Future<void> _enter() async {
    if (_selected.isEmpty) return;
    setState(() => _saving = true);
    final notifier = ref.read(userInterestsProvider.notifier);
    for (final id in _selected) {
      await notifier.addInterest(id);
    }
    await ref.read(userProfileProvider.notifier).setOnboarded();
    if (!mounted) return;
    setState(() => _saving = false);
    if (widget.fromSettings) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _toggle(String id, Color catColor) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else if (_selected.length < 3) {
        _selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          const PatternOverlay(opacity: 0.04),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: MavioColors.glass,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: MavioColors.glassBorder),
                          ),
                          child: const Icon(Icons.chevron_left,
                              color: MavioColors.textSecondary),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          _stepDot(active: true),
                          const SizedBox(width: 4),
                          _stepDot(active: true),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STEP 2 OF 2',
                          style: TextStyle(
                            fontSize: 11,
                            color: MavioColors.saffron,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'What moves you?',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pick up to 3 — we\'ll build your feed around them',
                          style: TextStyle(
                              fontSize: 13, color: MavioColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: List.generate(3, (i) {
                            final filled = _selected.length > i;
                            return Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                height: 4,
                                margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                                decoration: BoxDecoration(
                                  gradient: filled ? MavioGradients.brand : null,
                                  color: filled
                                      ? null
                                      : Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),
                        cats.when(
                          loading: () => const Center(
                              child: CircularProgressIndicator(
                                  color: MavioColors.saffron)),
                          error: (e, _) => Text('Error: $e',
                              style: const TextStyle(
                                  color: MavioColors.textSecondary)),
                          data: (list) => GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 9,
                              crossAxisSpacing: 9,
                              childAspectRatio: 1.4,
                            ),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final cat = list[i];
                              final sel = _selected.contains(cat.id);
                              final disabled =
                                  !sel && _selected.length >= 3;
                              return GestureDetector(
                                onTap: disabled
                                    ? null
                                    : () => _toggle(cat.id, cat.color),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? cat.color.withValues(alpha: 0.1)
                                        : MavioColors.glass,
                                    border: Border.all(
                                      color: sel
                                          ? cat.color.withValues(alpha: 0.4)
                                          : MavioColors.glassBorder,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: sel
                                        ? [
                                            BoxShadow(
                                                color: cat.color
                                                    .withValues(alpha: 0.16),
                                                blurRadius: 24)
                                          ]
                                        : null,
                                  ),
                                  child: Opacity(
                                    opacity: disabled ? 0.4 : 1.0,
                                    child: Stack(
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(cat.emoji,
                                                style: const TextStyle(
                                                    fontSize: 28)),
                                            const SizedBox(height: 8),
                                            Text(
                                              cat.name,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: sel
                                                    ? Colors.white
                                                    : MavioColors.textSecondary,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                        if (sel)
                                          Positioned(
                                            top: 0,
                                            right: 0,
                                            child: Container(
                                              width: 17,
                                              height: 17,
                                              decoration: BoxDecoration(
                                                color: cat.color,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(Icons.check,
                                                  size: 10,
                                                  color: Colors.white),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        MavioButton(
                          label: 'Enter Mavio →',
                          onTap: _selected.isEmpty ? null : _enter,
                          isLoading: _saving,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepDot({required bool active}) => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 20,
        height: 4,
        decoration: BoxDecoration(
          gradient: active ? MavioGradients.brand : null,
          color: active ? null : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(2),
        ),
      );
}
