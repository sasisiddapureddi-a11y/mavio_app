import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/card_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/languages_provider.dart';
import '../../providers/downloads_provider.dart';
import '../../providers/interactions_provider.dart';
import '../../providers/feed_provider.dart';
import '../../providers/app_state_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _selectedTab = 0; // 0: Liked, 1: Saved, 2: Shared

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SettingsSheet(
        onSelectTab: (index) {
          setState(() => _selectedTab = index);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).profile;

    final phoneDigits = (profile?.phone ?? '').replaceAll(RegExp(r'\D'), '');
    final phone = phoneDigits.isNotEmpty ? '+91 $phoneDigits' : '+91 98765 43210';
    final initial = phoneDigits.isNotEmpty ? phoneDigits[phoneDigits.length - 1] : 'U';

    final langsAsync = ref.watch(languagesProvider);
    final langsList = langsAsync.valueOrNull ?? const [];
    final langCode = profile?.languageCode;
    final lang = langsList.where((l) {
      final byId =
          profile?.languageId != null && l.id == profile?.languageId;
      final byCode = langCode != null && l.code == langCode;
      return byId || byCode;
    }).isNotEmpty
        ? langsList.firstWhere((l) {
            final byId =
                profile?.languageId != null && l.id == profile?.languageId;
            final byCode = langCode != null && l.code == langCode;
            return byId || byCode;
          })
        : null;
    final langDisplay = lang?.name ?? (langCode == 'te' ? 'తెలుగు' : 'English');
    final langEn = () {
      switch ((langCode ?? '').toLowerCase()) {
        case 'te': return 'Telugu';
        case 'hi': return 'Hindi';
        case 'ta': return 'Tamil';
        case 'kn': return 'Kannada';
        case 'ml': return 'Malayalam';
        case 'mr': return 'Marathi';
        case 'bn': return 'Bengali';
        case 'en': return 'English';
      }
      return 'Language';
    }();

    // Get interaction data
    final likedIds = ref.watch(likedCardsProvider);
    final feed = ref.watch(feedProvider);
    final downloads = ref.watch(downloadsProvider);
    final savedCards = downloads.map((e) => e.card).toList();
    final likedCards = feed.cards.where((c) => likedIds.contains(c.id)).toList();

    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          // Saffron radial glow behind header
          Positioned(
            top: -120,
            left: MediaQuery.of(context).size.width / 2 - 210,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    MavioColors.saffron.withValues(alpha: 0.15),
                    Colors.transparent
                  ],
                  stops: const [0.0, 0.6],
                ),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Top Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'PROFILE',
                          style: TextStyle(
                            fontFamily: 'Baloo 2',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.55),
                            letterSpacing: 2,
                          ),
                        ),
                        GestureDetector(
                          onTap: _openSettings,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: const Icon(
                              Icons.settings_outlined,
                              size: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Hero Avatar & Info
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 22),
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: MavioGradients.brand,
                            boxShadow: [
                              BoxShadow(
                                color: MavioColors.saffron.withValues(alpha: 0.35),
                                blurRadius: 40,
                                offset: const Offset(0, 12),
                              )
                            ],
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: MavioColors.inkSurf,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initial, // Last digit of phone or User Initial
                              style: const TextStyle(
                                fontFamily: 'Baloo 2',
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Mavio User',
                          style: TextStyle(
                            fontFamily: 'Baloo 2',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phone,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Language Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: MavioColors.saffronDim,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: MavioColors.saffron.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.language,
                                  size: 13, color: MavioColors.saffron),
                              const SizedBox(width: 8),
                              Text(
                                langDisplay,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: MavioColors.saffron,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '· $langEn',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: MavioColors.saffron.withValues(alpha: 0.65),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Stats Grid
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStat('Liked', likedIds.length.toString(), false),
                          _buildStat('Shared', '42', false),
                          _buildStat('Saved', savedCards.length.toString(), false),
                          _buildStat('Streak', '12d', true),
                        ],
                      ),
                    ),
                  ),
                ),

                // Segmented Tabs
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        children: ['Liked', 'Saved', 'Shared']
                            .asMap()
                            .entries
                            .map((entry) {
                          final isSelected = _selectedTab == entry.key;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedTab = entry.key),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? MavioColors.saffron
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  entry.value,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                // Grid of Saved Cards or Empty State
                if (_selectedTab == 0 && likedCards.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        childAspectRatio: 9 / 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return _buildSavedThumb(likedCards[index], icon: Icons.favorite, iconColor: MavioColors.saffron);
                        },
                        childCount: likedCards.length,
                      ),
                    ),
                  )
                else if (_selectedTab == 1 && savedCards.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        childAspectRatio: 9 / 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return _buildSavedThumb(savedCards[index], icon: Icons.download, iconColor: MavioColors.saffron);
                        },
                        childCount: savedCards.length,
                      ),
                    ),
                  )
                else
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40, bottom: 40),
                      child: Column(
                        children: [
                          Icon(
                            _selectedTab == 0 ? Icons.favorite_border : (_selectedTab == 1 ? Icons.download_outlined : Icons.share_outlined),
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedTab == 0 ? 'No liked cards yet' : (_selectedTab == 1 ? 'No saved cards yet' : 'No shared cards yet'),
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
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

  Widget _buildStat(String label, String value, bool isAccent) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Baloo 2',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isAccent ? MavioColors.saffron : Colors.white,
            height: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.5),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildSavedThumb(
    CardModel card, {
    required IconData icon,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: () => context.push('/wallpaper', extra: card),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          color: MavioColors.inkCard,
          image: card.thumbUrl.isNotEmpty
              ? DecorationImage(
                  image: CachedNetworkImageProvider(card.thumbUrl),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: [0.4, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 6,
              right: 6,
              bottom: 12,
              child: Text(
                card.tags.isNotEmpty ? card.tags.first : 'Saved Card',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 9, color: iconColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// =========================================
/// SETTINGS SHEET WIDGET
/// =========================================
class SettingsSheet extends ConsumerStatefulWidget {
  final Function(int) onSelectTab;
  const SettingsSheet({super.key, required this.onSelectTab});

  @override
  ConsumerState<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<SettingsSheet> {
  bool _notifications = true;
  bool _darkMode = true;

  @override
  Widget build(BuildContext context) {
    final downloads = ref.watch(downloadsProvider);
    final savedCount = downloads.length;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: MavioColors.inkSurf,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            children: [
              // Handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Settings',
                      style: TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            size: 16, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  children: [
                    _buildGroup('PREFERENCES', [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          context.push('/language', extra: 'settings');
                        },
                        child: _buildRow(Icons.language, MavioColors.saffron, 'Language', 'Telugu', isChevron: true),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          context.push('/interests', extra: 'settings');
                        },
                        child: _buildRow(Icons.auto_awesome, Colors.purpleAccent, 'Interests', 'Manage Feed Categories', isChevron: true),
                      ),
                      _buildRow(Icons.notifications, MavioColors.gold,
                          'Notifications', _notifications ? 'Daily at 8 AM' : 'Off',
                          trailing: _buildToggle(_notifications,
                              (val) => setState(() => _notifications = val))),
                      _buildRow(Icons.dark_mode, Colors.indigoAccent,
                          'Dark mode', _darkMode ? 'On' : 'Off',
                          trailing: _buildToggle(_darkMode,
                              (val) => setState(() => _darkMode = val))),
                    ]),
                    const SizedBox(height: 8),
                    _buildGroup('ACCOUNT', [
                      _buildRow(Icons.person, Colors.greenAccent, 'Phone number', 'Your Number', isChevron: false),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: _buildRow(Icons.shield, Colors.blueAccent, 'Privacy', 'Data & controls', isChevron: true),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          widget.onSelectTab(1); // Go to Saved tab
                        },
                        child: _buildRow(Icons.download, Colors.pinkAccent, 'Downloads', '$savedCount cards saved', isChevron: true),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    _buildGroup('SUPPORT', [
                      _buildRow(Icons.help_outline, Colors.tealAccent,
                          'Help & FAQ', null,
                          isChevron: true),
                      _buildRow(Icons.info_outline, Colors.orangeAccent,
                          'About Mavio', 'v1.0.0',
                          isChevron: true),
                    ]),
                    const SizedBox(height: 18),
                    // Sign Out Button
                    GestureDetector(
                      onTap: () async {
                        await ref.read(authServiceProvider).signOut();
                        ref.read(previewModeProvider.notifier).state = false;
                        ref.read(userProfileProvider.notifier).reset();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5A7E).withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFFF5A7E).withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: Color(0xFFFF5A7E), size: 16),
                            SizedBox(width: 8),
                            Text(
                              'Sign out',
                              style: TextStyle(
                                color: Color(0xFFFF5A7E),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'mavio · made in Hyderabad'.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.25),
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroup(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.4),
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }

  Widget _buildRow(IconData icon, Color accent, String label, String? value,
      {bool isChevron = false, Widget? trailing}) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
                ),
                if (value != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    value,
                    style: TextStyle(
                        fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
                  ),
                ]
              ],
            ),
          ),
          if (isChevron)
            Icon(Icons.chevron_right,
                color: Colors.white.withValues(alpha: 0.4), size: 18),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildToggle(bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 40,
        height: 24,
        decoration: BoxDecoration(
          color: value ? MavioColors.saffron : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(100),
          boxShadow: value
              ? [
                  BoxShadow(
                      color: MavioColors.saffron.withValues(alpha: 0.35),
                      blurRadius: 12)
                ]
              : [],
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              top: 2,
              left: value ? 18 : 2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}