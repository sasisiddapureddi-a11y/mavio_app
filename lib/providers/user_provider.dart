import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants.dart';
import '../config/supabase_config.dart';
import '../utils/app_log.dart';
import '../models/user_profile_model.dart';

@immutable
class UserProfileSession {
  final UserProfileModel? profile;
  final bool loadAttempted;

  const UserProfileSession({
    this.profile,
    this.loadAttempted = false,
  });

  UserProfileSession copyWith({
    UserProfileModel? profile,
    bool? loadAttempted,
  }) =>
      UserProfileSession(
        profile: profile ?? this.profile,
        loadAttempted: loadAttempted ?? this.loadAttempted,
      );
}

class UserProfileNotifier extends StateNotifier<UserProfileSession> {
  UserProfileNotifier() : super(const UserProfileSession());

  void reset() {
    state = const UserProfileSession();
  }

  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      state = const UserProfileSession(profile: null, loadAttempted: false);
      return;
    }
    try {
      final data = await supabase
          .from('user_profiles')
          .select('*, languages(code)')
          .eq('id', user.id)
          .maybeSingle()
          .timeout(AppConstants.networkTimeout);
      if (data != null) {
        state = UserProfileSession(
          profile: UserProfileModel.fromJson(data),
          loadAttempted: true,
        );
      } else {
        state = const UserProfileSession(profile: null, loadAttempted: true);
      }
    } catch (e, stack) {
      AppLog.d('Error in loadProfile: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'load_profile');
      state = UserProfileSession(profile: state.profile, loadAttempted: true);
    }
  }

  Future<void> updateLanguage(String langId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase
        .from('user_profiles')
        .upsert({'id': user.id, 'language_id': langId});
    await loadProfile();
  }

  Future<void> setOnboarded() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase
        .from('user_profiles')
        .upsert({'id': user.id, 'is_onboarded': true});
    final p = state.profile;
    if (p != null) {
      state = state.copyWith(profile: p.copyWith(isOnboarded: true));
    }
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileSession>(
  (ref) => UserProfileNotifier(),
);

final languageCodeProvider = Provider<String?>(
  (ref) => ref.watch(userProfileProvider).profile?.languageCode,
);

class UserInterestsNotifier extends StateNotifier<List<String>> {
  UserInterestsNotifier() : super([]);

  Future<void> loadInterests() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final data = await supabase
          .from('user_interests')
          .select('category_id')
          .eq('user_id', user.id)
          .timeout(AppConstants.networkTimeout);
      state = (data as List).map((e) => e['category_id'] as String).toList();
    } catch (e, stack) {
      AppLog.d('Error in loadInterests: $e\n$stack');
      await AppLog.recordNonFatal(e, stack, reason: 'load_interests');
    }
  }

  Future<void> addInterest(String catId) async {
    if (state.length >= 3 || state.contains(catId)) return;
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase.from('user_interests').upsert({
      'user_id': user.id,
      'category_id': catId,
    });
    state = [...state, catId];
  }

  Future<void> removeInterest(String catId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase
        .from('user_interests')
        .delete()
        .eq('user_id', user.id)
        .eq('category_id', catId);
    state = state.where((id) => id != catId).toList();
  }
}

final userInterestsProvider =
    StateNotifierProvider<UserInterestsNotifier, List<String>>(
  (ref) => UserInterestsNotifier(),
);
