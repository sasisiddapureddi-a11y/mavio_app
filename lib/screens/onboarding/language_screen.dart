import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/languages_provider.dart';
import '../../providers/user_provider.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  final String? source;
  const LanguageScreen({super.key, this.source});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String? _selectedLangId;

  final List<Map<String, String>> _langs = [
    {'code': 'te', 'name': 'తెలుగు', 'en': 'Telugu'},
    {'code': 'hi', 'name': 'हिन्दी', 'en': 'Hindi'},
    {'code': 'ta', 'name': 'தமிழ்', 'en': 'Tamil'},
    {'code': 'kn', 'name': 'ಕನ್ನಡ', 'en': 'Kannada'},
    {'code': 'ml', 'name': 'മലയാളം', 'en': 'Malayalam'},
    {'code': 'mr', 'name': 'मराठी', 'en': 'Marathi'},
    {'code': 'bn', 'name': 'বাংলা', 'en': 'Bengali'},
    {'code': 'en', 'name': 'English', 'en': 'English'},
  ];

  Future<void> _onNext() async {
    if (_selectedLangId == null) return;
    await ref.read(userProfileProvider.notifier).updateLanguage(_selectedLangId!);
    if (!mounted) return;
    if (widget.source == 'settings') {
      context.pop();
    } else {
      context.push('/interests');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSettings = widget.source == 'settings';
    final langsAsync = ref.watch(languagesProvider);
    final langs = langsAsync.valueOrNull ?? const [];

    // Initialize selection once languages load (prefer user profile language if set).
    final profile = ref.watch(userProfileProvider).profile;
    _selectedLangId ??= () {
      final fromProfile = profile?.languageId;
      if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
      for (final l in langs) {
        if (l.code == 'te') return l.id;
      }
      return langs.isNotEmpty ? langs.first.id : null;
    }();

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
                    Text('Step 1 of 2', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5), fontWeight: FontWeight.w600, letterSpacing: 1)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Container(height: 3, decoration: BoxDecoration(color: MavioColors.saffron, borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(width: 6),
                    Expanded(child: Container(height: 3, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(2)))),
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
              
              const Text('Choose your language', style: TextStyle(fontFamily: 'Baloo 2', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
              const SizedBox(height: 4),
              Text('You can change this anytime in settings.', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.55))),
              const SizedBox(height: 22),
              
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: langs.isNotEmpty ? langs.length : _langs.length,
                  itemBuilder: (context, index) {
                    final dbLang = langs.isNotEmpty ? langs[index] : null;
                    final name = dbLang?.name ?? _langs[index]['name']!;
                    final en = dbLang?.code.toUpperCase() ?? _langs[index]['en']!;
                    final id = dbLang?.id;
                    final active = id != null && _selectedLangId == id;
                    return GestureDetector(
                      onTap: id == null ? null : () => setState(() => _selectedLangId = id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: active ? MavioColors.saffronDim : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: active ? MavioColors.saffron : Colors.white.withValues(alpha: 0.08), width: 1.5),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (active)
                              Positioned(
                                top: 10, right: 10,
                                child: Container(
                                  width: 20, height: 20,
                                  decoration: const BoxDecoration(color: MavioColors.saffron, shape: BoxShape.circle),
                                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(en, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: active ? Colors.white.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.45), letterSpacing: 0.5)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 12),
                child: GestureDetector(
                  onTap: _selectedLangId == null ? null : _onNext,
                  child: Container(
                    width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(gradient: MavioGradients.brand, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: MavioColors.saffron.withValues(alpha: 0.35), blurRadius: 28, offset: const Offset(0, 12))]),
                    alignment: Alignment.center,
                    child: const Text('Continue', style: TextStyle(fontFamily: 'Baloo 2', color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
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