import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';
import '../services/interaction_service.dart';

final interactionServiceProvider =
    Provider<InteractionService>((ref) => InteractionService());

class LikedCardsNotifier extends StateNotifier<Set<String>> {
  LikedCardsNotifier() : super(const {});

  Future<void> loadLikedCards() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final data = await supabase
          .from('user_likes')
          .select('card_id')
          .eq('user_id', user.id);
      state = Set.unmodifiable(
          (data as List).map((e) => e['card_id'] as String).toSet());
    } catch (_) {}
  }

  Future<void> like(String cardId) async {
    state = {...state, cardId};
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      await supabase
          .from('user_likes')
          .upsert({'user_id': user.id, 'card_id': cardId});
    } catch (_) {}
  }

  Future<void> unlike(String cardId) async {
    state = state.difference({cardId});
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      await supabase
          .from('user_likes')
          .delete()
          .eq('user_id', user.id)
          .eq('card_id', cardId);
    } catch (_) {}
  }
}

final likedCardsProvider =
    StateNotifierProvider<LikedCardsNotifier, Set<String>>(
  (ref) => LikedCardsNotifier(),
);
