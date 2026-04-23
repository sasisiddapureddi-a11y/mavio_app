import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _resendCountdown = 30;
  Timer? _timer;
  bool _hasError = false;
  bool _verifying = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startTimer();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _focusNodes[0].requestFocus();
    });
  }

  void _startTimer() {
    setState(() => _resendCountdown = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      // Paste support: if user pastes full OTP into one box.
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 6) {
        for (var i = 0; i < 6; i++) {
          _controllers[i].text = digits[i];
        }
        _focusNodes[5].requestFocus();
        _checkAutoSubmit();
        return;
      }
    }
    setState(() {
      _hasError = false;
      _errorText = null;
    });
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    _checkAutoSubmit();
  }

  String _code() => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    final code = _code();
    if (code.length != 6) return;
    if (_verifying) return;

    final digits = widget.phone.replaceAll(RegExp(r'\D'), '');
    // QA backdoor: allow only this test number to proceed using the configured bypass OTP.
    // This keeps the rest of the app production-authenticated.
    if (digits == '9999999999' && code == AppConstants.testOtpBypass) {
      ref.read(previewModeProvider.notifier).state = true;
      if (!mounted) return;
      context.go('/home');
      return;
    }

    setState(() {
      _verifying = true;
      _hasError = false;
      _errorText = null;
    });

    try {
      final res = await AuthService().verifyOtp(widget.phone, code);
      final session = res.session;
      if (session?.user == null) {
        setState(() {
          _hasError = true;
          _errorText = 'Verification failed. Please try again.';
        });
        return;
      }

      ref.read(previewModeProvider.notifier).state = false;

      // Load profile so router can correctly decide onboarding/home.
      await ref.read(userProfileProvider.notifier).loadProfile();

      if (!mounted) return;
      final profile = ref.read(userProfileProvider).profile;
      if (profile == null || !profile.isOnboarded) {
        context.go('/language');
      } else {
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorText = 'Invalid code or expired OTP. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _verifying = false);
      }
    }
  }

  Future<void> _checkAutoSubmit() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length == 6) {
      await _verify();
    }
  }

  Future<void> _resendOtp() async {
    if (_resendCountdown > 0) return;
    _startTimer();
    final ok = await AuthService().sendOtp(widget.phone);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _hasError = true;
        _errorText = 'Could not resend OTP. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) { c.dispose(); }
    for (var f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          // Top Left Saffron Glow
          Positioned(
            top: -60, left: -60,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    MavioColors.saffron.withValues(alpha: 0.14),
                    Colors.transparent
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _verifying ? null : () => context.go('/login'),
                    child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('Enter verification code', style: TextStyle(fontFamily: 'Baloo 2', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5, height: 1.15)),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'We sent a 6-digit code to\n'),
                        TextSpan(text: '+91 ${widget.phone}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: _verifying ? null : () => context.go('/login'),
                            child: const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text(
                                'Edit',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: MavioColors.saffron,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 48,
                        height: 54,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          enabled: !_verifying,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          maxLength: 1,
                          style: const TextStyle(
                            fontFamily: 'Baloo 2',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.06),
                            enabledBorder: outlineBorder(index),
                            focusedBorder: outlineBorder(index, active: true),
                          ),
                          onChanged: (val) => _onChanged(index, val),
                          onTapOutside: (_) => FocusScope.of(context).unfocus(),
                          onEditingComplete: _verify,
                          onSubmitted: (_) => _verify(),
                        ),
                      );
                    }),
                  ),
                  
                  if (_hasError) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5A7E).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFFF5A7E).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 14, color: Color(0xFFFF5A7E)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorText ?? 'Invalid code. Please try again.',
                              style: const TextStyle(color: Color(0xFFFF5A7E), fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),
                  Center(
                    child: _verifying
                        ? const Text(
                            'Verifying…',
                            style: TextStyle(fontSize: 13, color: MavioColors.textSecondary, fontWeight: FontWeight.w600),
                          )
                        : _resendCountdown > 0
                            ? Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.5),
                                  ),
                                  children: [
                                    const TextSpan(text: 'Resend code in '),
                                    TextSpan(
                                      text: '${_resendCountdown}s',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              )
                            : GestureDetector(
                                onTap: _resendOtp,
                                child: const Text(
                                  'Resend code',
                                  style: TextStyle(fontSize: 13, color: MavioColors.saffron, fontWeight: FontWeight.w700),
                                ),
                              ),
                  ),

                  const SizedBox(height: 18),
                  if (!_verifying)
                    Center(
                      child: Text(
                        'Tip: paste the OTP if you copied it',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.35),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder outlineBorder(int index, {bool active = false}) {
    final hasText = _controllers[index].text.isNotEmpty;
    final color = _hasError
        ? const Color(0xFFFF5A7E)
        : (hasText || active
            ? MavioColors.saffron
            : Colors.white.withValues(alpha: 0.1));
    return OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: 1.5));
  }
}