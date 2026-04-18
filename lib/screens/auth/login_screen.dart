import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/mavio_loader.dart';
import '../../widgets/common/pattern_overlay.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await ref.read(authServiceProvider).sendOtp(phone);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      context.go('/otp', extra: phone);
    } else {
      setState(() => _error = 'Failed to send OTP. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          const PatternOverlay(opacity: 0.04),
          const AmbientOrb(top: -80, right: -60, size: 260, color: Color(0x21FF6B00)),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const MavioLogoWidget(size: 64),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0x1FFF6B00),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0x47FF6B00)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: MavioColors.saffron,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'TELUGU, HINDI & MORE',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: MavioColors.saffron,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.12,
                              letterSpacing: -0.5,
                            ),
                            children: [
                              TextSpan(text: 'Content made\n'),
                              WidgetSpan(
                                child: _GradientText(
                                    'for you.', fontSize: 38),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Quotes, wishes & stories — in your language, every day.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: MavioColors.textSecondary,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                    decoration: BoxDecoration(
                      color: MavioColors.glass,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: MavioColors.glassBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MOBILE NUMBER',
                          style: TextStyle(
                            fontSize: 10,
                            color: MavioColors.textMuted,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0x0EFFFFFF),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 15),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    right: BorderSide(
                                        color: Color(0x14FFFFFF)),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Text('🇮🇳', style: TextStyle(fontSize: 16)),
                                    SizedBox(width: 6),
                                    Text(
                                      '+91',
                                      style: TextStyle(
                                        color: MavioColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter your number',
                                    hintStyle: TextStyle(
                                        color: MavioColors.textMuted,
                                        fontSize: 14),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 15),
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            style: const TextStyle(
                                color: Color(0xFFCF6679), fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _loading ? null : _sendOtp,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: MavioGradients.brand,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x60FF6B00),
                                  blurRadius: 36,
                                  offset: Offset(0, 10),
                                )
                              ],
                            ),
                            alignment: Alignment.center,
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white),
                                  )
                                : const Text(
                                    'Send OTP →',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                  fontSize: 11,
                                  color: MavioColors.textMuted,
                                  height: 1.6),
                              children: [
                                TextSpan(text: 'By continuing you agree to our '),
                                TextSpan(
                                    text: 'Terms',
                                    style: TextStyle(
                                        color: MavioColors.textSecondary)),
                                TextSpan(text: ' & '),
                                TextSpan(
                                    text: 'Privacy',
                                    style: TextStyle(
                                        color: MavioColors.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // ── PREVIEW BYPASS ── remove before production ──
                        GestureDetector(
                          onTap: () {
                            ref.read(previewModeProvider.notifier).state = true;
                            context.go('/home');
                          },
                          child: const Center(
                            child: Text(
                              'Preview without login →',
                              style: TextStyle(
                                fontSize: 12,
                                color: MavioColors.saffron,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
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
}

class _GradientText extends StatelessWidget {
  final String text;
  final double fontSize;
  const _GradientText(this.text, {required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => MavioGradients.brand.createShader(bounds),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
