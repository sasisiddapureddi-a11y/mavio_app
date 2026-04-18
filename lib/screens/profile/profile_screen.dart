import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/languages_provider.dart';
import '../../providers/user_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProfileProvider.notifier).loadProfile();
      ref.read(userInterestsProvider.notifier).loadInterests();
    });
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: MavioColors.inkSurf,
        title: const Text('Sign Out?',
            style: TextStyle(color: Colors.white)),
        content: const Text('You will need to log in again.',
            style: TextStyle(color: MavioColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: MavioColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out',
                style: TextStyle(color: Color(0xFFCF6679))),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // Disable preview mode so the router redirects to /login automatically
    // once the session is cleared.
    ref.read(previewModeProvider.notifier).state = false;
    await ref.read(authServiceProvider).signOut();
    // No context.go needed — _RouterNotifier fires on auth change and
    // the redirect sends unauthenticated users to /login.
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final interests = ref.watch(userInterestsProvider);
    final langs = ref.watch(languagesProvider);
    final user = ref.watch(currentUserProvider);

    final phone = profile?.phone ?? user?.phone ?? '—';
    final initial = phone.isNotEmpty ? phone[phone.length - 1] : 'M';

    final langName = langs.maybeWhen(
      data: (list) {
        if (profile?.languageId == null) return 'Not set';
        final match = list.where((l) => l.id == profile!.languageId);
        return match.isNotEmpty ? match.first.name : 'Not set';
      },
      orElse: () => '...',
    );

    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              color: const Color(0xF50A0714),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: const Text(
                'Profile',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              children: [
                // Avatar
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      gradient: MavioGradients.brand,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Color(0x52FF6B00),
                            blurRadius: 32,
                            offset: Offset(0, 8))
                      ],
                    ),
                    child: Center(
                      child: Text(
                        initial.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    phone,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(height: 32),

                // Settings list
                _Section(children: [
                  _SettingRow(
                    icon: Icons.language,
                    label: 'Language',
                    value: langName,
                    onTap: () => context.push('/language', extra: 'settings'),
                  ),
                  _Divider(),
                  _SettingRow(
                    icon: Icons.favorite_outline,
                    label: 'My Interests',
                    value: interests.isEmpty
                        ? 'None selected'
                        : '${interests.length} selected',
                    onTap: () => context.push('/interests', extra: 'settings'),
                  ),
                ]),
                const SizedBox(height: 12),
                _Section(children: [
                  _SwitchRow(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    value: _notifications,
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                ]),
                const SizedBox(height: 12),
                _Section(children: [
                  _SettingRow(
                    icon: Icons.info_outline,
                    label: 'About Mavio',
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'Mavio',
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(Icons.info_outline),
                      children: [
                        const Text('Mavio is your personalized content app.')
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _signOut,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: MavioColors.glass,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x33CF6679)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFCF6679)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'Mavio v1.0.0',
                    style: TextStyle(
                        fontSize: 11, color: MavioColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MavioColors.glass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MavioColors.glassBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        height: 0.5,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        color: MavioColors.glassBorder,
      );
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: MavioColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.white)),
            ),
            if (value != null)
              Text(value!,
                  style: const TextStyle(
                      fontSize: 13, color: MavioColors.textSecondary)),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                size: 16, color: MavioColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MavioColors.textSecondary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 14, color: Colors.white)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: MavioColors.saffron,
          ),
        ],
      ),
    );
  }
}
