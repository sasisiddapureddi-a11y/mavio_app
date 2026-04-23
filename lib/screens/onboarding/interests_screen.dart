import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/categories_provider.dart';
import '../../providers/user_provider.dart';

class InterestsScreen extends ConsumerStatefulWidget {
  final String? source;
  const InterestsScreen({super.key, this.source});

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  final Set<String> _selected = {};
  bool _saving = false;

  void _toggle(String key) {
    setState(() {
      if (_selected.contains(key)) {
        _selected.remove(key);
      } else if (_selected.length < 3) {
        _selected.add(key);
      }
    });
  }

  Future<void> _onFinish() async {
    if (_selected.isEmpty) return;
    if (_saving) return;
    setState(() => _saving = true);

    try {
      // Persist interests (category IDs) to Supabase via provider
      final notifier = ref.read(userInterestsProvider.notifier);
      await notifier.loadInterests();
      final existing = ref.read(userInterestsProvider).toSet();

      // Remove any interests not selected (keep at most 3)
      for (final id in existing.difference(_selected)) {
        await notifier.removeInterest(id);
      }
      // Add newly selected
      for (final id in _selected.difference(existing)) {
        await notifier.addInterest(id);
      }

      // Mark profile onboarded
      await ref.read(userProfileProvider.notifier).setOnboarded();
      await ref.read(userProfileProvider.notifier).loadProfile();
    } finally {
      if (mounted) setState(() => _saving = false);
    }

    if (!mounted) return;
    if (widget.source == 'settings') {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final canNext = _selected.isNotEmpty;
    final isSettings = widget.source == 'settings';
    final catsAsync = ref.watch(categoriesProvider);
    final cats = catsAsync.valueOrNull ?? const [];
    
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isSettings) ...[
                Row(
                  children: [
                    Text('Step 2 of 2', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5), fontWeight: FontWeight.w600, letterSpacing: 1)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Container(height: 3, decoration: BoxDecoration(color: MavioColors.saffron, borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(width: 6),
                    Expanded(child: Container(height: 3, decoration: BoxDecoration(color: MavioColors.saffron, borderRadius: BorderRadius.circular(2)))),
                  ],
                ),
                const SizedBox(height: 20),
              ] else ...[
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 20),
              ],

              const Text('What do you love?', style: TextStyle(fontFamily: 'Baloo 2', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
              const SizedBox(height: 4),
              Text('Pick up to 3. We\'ll tailor your feed.', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.55))),
              const SizedBox(height: 14),
              Text('${_selected.length}/3 selected', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _selected.length == 3 ? MavioColors.saffron : Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 14),

              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: cats.length,
                  itemBuilder: (context, index) {
                    final cat = cats[index];
                    final active = _selected.contains(cat.id);
                    final disabled = !active && _selected.length >= 3;
                    final color = cat.color;
                    
                    return GestureDetector(
                      onTap: (_saving || disabled) ? null : () => _toggle(cat.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: active ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                          color: active ? null : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: active ? null : Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1.5),
                        ),
                        child: Opacity(
                          opacity: disabled ? 0.45 : 1.0,
                          child: Stack(
                            children: [
                              if (active)
                                Positioned(
                                  right: -14,
                                  top: -14,
                                  child: Icon(
                                    Icons.diamond_outlined,
                                    color: Colors.white.withValues(alpha: 0.25),
                                    size: 72,
                                  ),
                                ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cat.emoji,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? Colors.white.withValues(alpha: 0.92)
                                          : Colors.white.withValues(alpha: 0.5),
                                      height: 1.1,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cat.name, style: const TextStyle(fontFamily: 'Baloo 2', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                                      const SizedBox(height: 2),
                                      Text(cat.slug.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: active ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.35))),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 12),
                child: GestureDetector(
                  onTap: _saving ? null : _onFinish,
                  child: AnimatedContainer(duration: const Duration(milliseconds: 160), width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16), decoration: BoxDecoration(gradient: canNext ? MavioGradients.brand : null, color: canNext ? null : Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14), boxShadow: canNext ? [BoxShadow(color: MavioColors.saffron.withValues(alpha: 0.35), blurRadius: 28, offset: const Offset(0, 12))] : []), alignment: Alignment.center, child: Text(isSettings ? 'Save Interests' : 'Finish & enter Mavio', style: TextStyle(fontFamily: 'Baloo 2', color: canNext ? Colors.white : Colors.white.withValues(alpha: 0.35), fontSize: 16, fontWeight: FontWeight.w700))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}