import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/languages_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/mavio_button.dart';
import '../../widgets/common/pattern_overlay.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  final bool fromSettings;
  const LanguageScreen({super.key, this.fromSettings = false});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String? _selectedId;
  bool _saving = false;

  Future<void> _continue() async {
    if (_selectedId == null) return;
    setState(() => _saving = true);
    await ref.read(userProfileProvider.notifier).updateLanguage(_selectedId!);
    if (!mounted) return;
    setState(() => _saving = false);
    if (widget.fromSettings) {
      context.pop();
    } else {
      context.go('/interests');
    }
  }

  @override
  Widget build(BuildContext context) {
    final langs = ref.watch(languagesProvider);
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
                          _stepDot(active: false),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STEP 1 OF 2',
                          style: TextStyle(
                            fontSize: 11,
                            color: MavioColors.saffron,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Pick your language',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Content will be shown in your chosen language',
                          style: TextStyle(
                              fontSize: 13, color: MavioColors.textSecondary),
                        ),
                        const SizedBox(height: 28),
                        langs.when(
                          loading: () => const Center(
                              child: CircularProgressIndicator(
                                  color: MavioColors.saffron)),
                          error: (e, _) => Text('Error: $e',
                              style: const TextStyle(
                                  color: MavioColors.textSecondary)),
                          data: (list) => Column(
                            children: list
                                .map((lang) => _LangTile(
                                      name: lang.name,
                                      code: lang.code,
                                      selected: _selectedId == lang.id,
                                      onTap: () =>
                                          setState(() => _selectedId = lang.id),
                                    ))
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 28),
                        MavioButton(
                          label: 'Continue →',
                          onTap: _selectedId == null ? null : _continue,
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
        width: active ? 20 : 8,
        height: 4,
        decoration: BoxDecoration(
          gradient: active ? MavioGradients.brand : null,
          color: active ? null : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(2),
        ),
      );
}

class _LangTile extends StatelessWidget {
  final String name;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  const _LangTile({
    required this.name,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  static const _nativeNames = {
    'te': 'తెలుగు',
    'hi': 'हिंदी',
    'ta': 'தமிழ்',
    'kn': 'ಕನ್ನಡ',
    'ml': 'മലയാളം',
    'en': 'English',
    'mr': 'मराठी',
    'bn': 'বাংলা',
  };

  @override
  Widget build(BuildContext context) {
    final native = _nativeNames[code] ?? name;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        decoration: BoxDecoration(
          color: selected ? MavioColors.saffronDim : MavioColors.glass,
          border: Border.all(
            color: selected ? MavioColors.saffronBorder : MavioColors.glassBorder,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: MavioColors.saffron.withValues(alpha: 0.14),
                      blurRadius: 24)
                ]
              : null,
        ),
        child: Row(
          children: [
            const Text('🇮🇳', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : MavioColors.textSecondary,
                    ),
                  ),
                  Text(
                    native,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? MavioColors.saffron : MavioColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? MavioGradients.brand : null,
                border: selected
                    ? null
                    : Border.all(color: MavioColors.glassBorder),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
