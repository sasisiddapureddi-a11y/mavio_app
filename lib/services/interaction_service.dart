import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../config/env.dart';
import '../config/supabase_config.dart';

class InteractionService {
  Future<void> trackInteraction(String cardId, String action) async {
    final token = supabase.auth.currentSession?.accessToken;
    if (token == null) return;

    try {
      await http
          .post(
            Uri.parse(Env.trackInteractionUrl),
            headers: {
              'Authorization': 'Bearer $token',
              'apikey': Env.supabaseAnonKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'card_id': cardId, 'action': action}),
          )
          .timeout(AppConstants.networkTimeout);
    } catch (_) {
      // Fire-and-forget — don't fail the UI for tracking errors
    }
  }
}
