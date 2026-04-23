import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants.dart';
import '../config/supabase_config.dart';
import '../services/interaction_service.dart';
import '../utils/app_log.dart';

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
          .eq('user_id', user.id)
          .timeout(AppConstants.networkTimeout);
      state = Set.unmodifiable(
          (data as List).map((e) => e['card_id'] as String).toSet());
    } catch (e, stack) {
      AppLog.d('Error in loadLikedCards: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'load_liked_cards');
    }
  }

  Future<void> like(String cardId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final previous = Set<String>.from(state);
    state = {...state, cardId};
    try {
      await supabase
          .from('user_likes')
          .upsert({'user_id': user.id, 'card_id': cardId})
          .timeout(AppConstants.networkTimeout);
    } catch (e, stack) {
      state = previous;
      AppLog.d('Error in like: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'like_card');
    }
  }

  Future<void> unlike(String cardId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final previous = Set<String>.from(state);
    state = state.difference({cardId});
    try {
      await supabase
          .from('user_likes')
          .delete()
          .eq('user_id', user.id)
          .eq('card_id', cardId)
          .timeout(AppConstants.networkTimeout);
    } catch (e, stack) {
      state = previous;
      AppLog.d('Error in unlike: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'unlike_card');
    }
  }
}

final likedCardsProvider =
    StateNotifierProvider<LikedCardsNotifier, Set<String>>(
  (ref) => LikedCardsNotifier(),
);
