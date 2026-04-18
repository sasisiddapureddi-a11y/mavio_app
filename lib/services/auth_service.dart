import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';
import '../config/supabase_config.dart';

class AuthService {
  // Headers for unauthenticated edge function calls (uses anon key).
  static Map<String, String> get _anonHeaders => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${Env.supabaseAnonKey}',
        'apikey': Env.supabaseAnonKey,
      };

  String _formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) return '+$digits';
    if (digits.length == 10) return '+91$digits';
    return '+$digits';
  }

  Future<bool> sendOtp(String phone) async {
    final formatted = _formatPhone(phone);
    try {
      final res = await http.post(
        Uri.parse(Env.sendOtpUrl),
        headers: _anonHeaders,
        body: jsonEncode({'phone': formatted}),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<AuthResponse> verifyOtp(String phone, String token) async {
    final formatted = _formatPhone(phone);
    return supabase.auth.verifyOTP(
      phone: formatted,
      token: token,
      type: OtpType.sms,
    );
  }

  User? getCurrentUser() => supabase.auth.currentUser;

  Future<void> signOut() => supabase.auth.signOut();

  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;
}
