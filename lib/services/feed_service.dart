import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../config/env.dart';
import '../config/supabase_config.dart';
import '../models/card_model.dart';
import '../models/festival_model.dart';

class FeedResponse {
  final List<CardModel> cards;
  final bool hasMore;
  final FestivalModel? todayFestival;

  const FeedResponse({
    required this.cards,
    required this.hasMore,
    this.todayFestival,
  });
}

class FeedService {
  Future<String> _getToken() async =>
      supabase.auth.currentSession?.accessToken ?? Env.supabaseAnonKey;

  Future<FeedResponse> getFeed({
    int page = 0,
    int limit = 20,
    String? categoryId,
    String? occasion,
    bool sortByTrending = false,
  }) async {
    final token = await _getToken();
    final uri = Uri.parse(Env.getFeedUrl).replace(queryParameters: {
      'page': page.toString(),
      'limit': limit.toString(),
      if (categoryId != null) 'category_id': categoryId,
      if (occasion != null) 'occasion': occasion,
      if (sortByTrending) 'sort': 'trending',
    });

    final res = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'apikey': Env.supabaseAnonKey,
      'Content-Type': 'application/json',
    }).timeout(AppConstants.networkTimeout);

    if (res.statusCode != 200) {
      throw Exception('Feed error: ${res.statusCode}');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as List? ?? [];
    final meta = body['meta'] as Map<String, dynamic>? ?? {};

    final cards = data
        .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
        .toList();

    FestivalModel? festival;
    if (meta['today_festival'] != null) {
      festival = FestivalModel.fromJson(
          meta['today_festival'] as Map<String, dynamic>);
    }

    return FeedResponse(
      cards: cards,
      hasMore: meta['has_more'] as bool? ?? false,
      todayFestival: festival,
    );
  }

  Future<FeedResponse> getExploreCards(String categoryId) =>
      getFeed(categoryId: categoryId);
}
