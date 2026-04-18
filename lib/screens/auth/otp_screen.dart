import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/pattern_overlay.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _ctrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());
  bool _loading = false;
  String? _error;
  int _countdown = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    setState(() {
      _countdown = 30;
      _canResend = false;
    });
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _countdown--;
        if (_countdown <= 0) _canResend = true;
      });
      return _countdown > 0;
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls) { c.dispose(); }
    for (final n in _nodes) { n.dispose(); }
    super.dispose();
  }

  String get _otp => _ctrls.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length < 6) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res =
          await ref.read(authServiceProvider).verifyOtp(widget.phone, _otp);
      if (!mounted) return;
      if (res.session != null) {
        await ref.read(userProfileProvider.notifier).loadProfile();
        if (!mounted) return;
        final profile = ref.read(userProfileProvider);
        if (profile == null || !profile.isOnboarded) {
          context.go('/language');
        } else {
          context.go('/home');
        }
      } else {
        setState(() => _error = 'Invalid OTP. Please try again.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Invalid OTP. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onDigitEntered(int index, String val) {
    if (val.isNotEmpty && index < 5) {
      _nodes[index + 1].requestFocus();
    }
    if (_otp.length == 6) _verify();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filledCount = _ctrls.where((c) => c.text.isNotEmpty).length;
    return Scaffold(
      backgroundColor: MavioColors.inkDeep,
      body: Stack(
        children: [
          const PatternOverlay(opacity: 0.04),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => context.go('/login'),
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
                  const SizedBox(height: 36),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: MavioColors.saffronDim,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: MavioColors.saffronBorder),
                    ),
                    child: const Text(
                      'VERIFICATION',
                      style: TextStyle(
                        fontSize: 10,
                        color: MavioColors.saffron,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Enter OTP',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sent to +91 ${widget.phone}',
                    style: const TextStyle(
                        fontSize: 13, color: MavioColors.textSecondary),
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: List.generate(6, (i) => _buildBox(i)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$filledCount of 6 digits entered',
                    style: const TextStyle(
                        fontSize: 11, color: MavioColors.textMuted),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: const TextStyle(
                            color: Color(0xFFCF6679), fontSize: 12)),
                  ],
                  const SizedBox(height: 32),
                  GestureDetector(
                    onTap: _loading ? null : _verify,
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
                              offset: Offset(0, 10))
                        ],
                      ),
                      alignment: Alignment.center,
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Verify & Continue',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text("Didn't receive? ",
                            style: TextStyle(
                                fontSize: 13,
                                color: MavioColors.textSecondary)),
                        GestureDetector(
                          onTap: _canResend
                              ? () {
                                  ref
                                      .read(authServiceProvider)
                                      .sendOtp(widget.phone);
                                  _startCountdown();
                                }
                              : null,
                          child: Text(
                            _canResend
                                ? 'Resend'
                                : 'Resend in 0:${_countdown.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              fontSize: 13,
                              color: _canResend
                                  ? MavioColors.saffron
                                  : MavioColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildBox(int i) {
    final filled = _ctrls[i].text.isNotEmpty;
    final isCurrent = _nodes[i].hasFocus;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 9),
        height: 58,
        decoration: BoxDecoration(
          color: filled ? MavioColors.saffronDim : MavioColors.glass,
          border: Border.all(
            color: filled
                ? MavioColors.saffron
                : isCurrent
                    ? MavioColors.saffron.withValues(alpha: 0.5)
                    : MavioColors.glassBorder,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: filled
              ? [
                  BoxShadow(
                      color: MavioColors.saffron.withValues(alpha: 0.22),
                      blurRadius: 20)
                ]
              : null,
        ),
        child: Stack(
          children: [
            TextField(
              controller: _ctrls[i],
              focusNode: _nodes[i],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
              onChanged: (v) => _onDigitEntered(i, v),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
            if (!filled)
              const Center(
                child: Text('·',
                    style: TextStyle(
                        fontSize: 24, color: MavioColors.textMuted)),
              ),
          ],
        ),
      ),
    );
  }
}
