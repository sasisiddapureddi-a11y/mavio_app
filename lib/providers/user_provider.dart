import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';
import '../models/user_profile_model.dart';

class UserProfileNotifier extends StateNotifier<UserProfileModel?> {
  UserProfileNotifier() : super(null);

  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final data = await supabase
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (data != null) {
        state = UserProfileModel.fromJson(data);
      }
    } catch (_) {}
  }

  Future<void> updateLanguage(String langId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase
        .from('user_profiles')
        .upsert({'id': user.id, 'language_id': langId});
    state = state?.copyWith(languageId: langId) ??
        UserProfileModel(
          id: user.id,
          phone: user.phone ?? '',
          languageId: langId,
          isOnboarded: false,
        );
  }

  Future<void> setOnboarded() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase
        .from('user_profiles')
        .upsert({'id': user.id, 'is_onboarded': true});
    state = state?.copyWith(isOnboarded: true);
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileModel?>(
  (ref) => UserProfileNotifier(),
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
          .eq('user_id', user.id);
      state = (data as List).map((e) => e['category_id'] as String).toList();
    } catch (_) {}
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
