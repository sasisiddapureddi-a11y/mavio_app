import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants.dart';
import '../config/supabase_config.dart';
import '../models/category_model.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final res = await supabase
      .from('categories')
      .select()
      .eq('is_active', true)
      .order('sort_order')
      .timeout(AppConstants.networkTimeout);
  return (res as List)
      .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList();
});
