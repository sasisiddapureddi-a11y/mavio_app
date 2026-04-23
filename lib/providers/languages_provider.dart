import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants.dart';
import '../config/supabase_config.dart';
import '../models/language_model.dart';

final languagesProvider = FutureProvider<List<LanguageModel>>((ref) async {
  final res = await supabase
      .from('languages')
      .select()
      .eq('is_active', true)
      .timeout(AppConstants.networkTimeout);
  return (res as List)
      .map((e) => LanguageModel.fromJson(e as Map<String, dynamic>))
      .toList();
});
