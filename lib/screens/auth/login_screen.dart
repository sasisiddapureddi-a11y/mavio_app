import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _termsRecognizer = TapGestureRecognizer();
  final _privacyRecognizer = TapGestureRecognizer();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _termsRecognizer.onTap = () => launchUrl(
          Uri.parse(AppConstants.termsUrl),
          mode: LaunchMode.externalApplication,
        );
    _privacyRecognizer.onTap = () => launchUrl(
          Uri.parse(AppConstants.privacyUrl),
          mode: LaunchMode.externalApplication,
        );
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty || phone.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    final firstDigit = int.parse(phone[0]);
    if (firstDigit < 6) {
      setState(() => _error = 'Enter a valid Indian mobile number');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    // Keep pre-OTP testability in debug, but use real OTP in production builds.
    final ok = kReleaseMode
        ? await ref.read(authServiceProvider).sendOtp(phone)
        : true;

    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      setState(() => _error = 'Failed to send OTP. Please try again.');
      return;
    }
    context.go('/otp', extra: phone);
  }

  @override
  Widget build(BuildContext context) {
    final phone = _phoneCtrl.text;
    final valid = phone.length == 10 && RegExp(r'^[6-9]').hasMatch(phone);
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    MavioColors.saffron.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: MavioGradients.brand,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      MavioColors.saffron.withValues(alpha: 0.33),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'm',
                              style: TextStyle(
                                fontFamily: 'Baloo 2',
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          const Text(
                            'Welcome to Mavio',
                            style: TextStyle(
                              fontFamily: 'Baloo 2',
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.60),
                                height: 1.5,
                              ),
                              children: const [
                                TextSpan(text: 'Enter your phone number to get started.\n'),
                                TextSpan(
                                  text: 'మీ ఫోన్ నంబర్ నమోదు చేయండి',
                                  style: TextStyle(
                                    fontFamily: 'Noto Serif Telugu',
                                    color: Color(0xBFFFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            'PHONE NUMBER',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.5),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: phone.isNotEmpty
                                    ? MavioColors.saffron.withValues(alpha: 0.4)
                                    : Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding:
                                      const EdgeInsets.only(right: 12),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      right: BorderSide(
                                          color: Color(0x1FFFFFFF)),
                                    ),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text('🇮🇳',
                                          style: TextStyle(fontSize: 16)),
                                      SizedBox(width: 8),
                                      Text(
                                        '+91',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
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
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: '98XXX XXXXX',
                                      hintStyle: TextStyle(
                                        color: Color(0x88FFFFFF),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                      ),
                                      border: InputBorder.none,
                                      counterText: '',
                                      contentPadding:
                                          EdgeInsets.only(left: 12),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.shield,
                                  size: 12,
                                  color:
                                      Colors.white.withValues(alpha: 0.40)),
                              const SizedBox(width: 6),
                              Text(
                                'We\'ll send an OTP to verify · Indian numbers only',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.40),
                                ),
                              ),
                            ],
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: Color(0xFFFF5A7E),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: (_loading || !valid) ? null : _sendOtp,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                gradient: valid ? MavioGradients.brand : null,
                                color: valid
                                    ? null
                                    : Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: valid
                                    ? [
                                        BoxShadow(
                                          color: MavioColors.saffron
                                              .withValues(alpha: 0.33),
                                          blurRadius: 28,
                                          offset: const Offset(0, 12),
                                        )
                                      ]
                                    : null,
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
                                  : Text(
                                      'Send OTP',
                                      style: TextStyle(
                                        fontFamily: 'Baloo 2',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: valid
                                            ? Colors.white
                                            : Colors.white.withValues(
                                                alpha: 0.35),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.35),
                                height: 1.6,
                              ),
                              children: [
                                const TextSpan(
                                    text: 'By continuing, you agree to our '),
                                TextSpan(
                                  text: 'Terms',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.60),
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _termsRecognizer,
                                ),
                                const TextSpan(text: ' & '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.60),
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _privacyRecognizer,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
