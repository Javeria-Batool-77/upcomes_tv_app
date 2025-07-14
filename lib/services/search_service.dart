// lib/services/search_service.dart

import 'dart:convert';
// ignore: unused_import
import 'package:http/http.dart' as http;
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class SearchService {
  // ========== SEARCH CONTENT ==========
  static Future<List<BasicContent>> searchContent({
    required String query,
    required String userId,
  }) async {
    final endpoint = '/search?q=$query&user_id=$userId';
    final response = await sendRequest(method: 'GET', endpoint: endpoint);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List items = data["items"] ?? [];
      return items.map((item) => BasicContent.fromJson(item)).toList();
    } else {
      throw Exception('Failed to search content: ${response.body}');
    }
  }

  // ========== FETCH SEARCH HISTORY ==========
  static Future<List<Map<String, dynamic>>> getSearchHistory({
    required String userId,
  }) async {
    final endpoint = '/search/history?user_id=$userId';
    final response = await sendRequest(method: 'GET', endpoint: endpoint);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List history = data["history"] ?? [];
      return history.map((h) => h as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to fetch search history: ${response.body}');
    }
  }

  // ========== CLEAR ALL SEARCH HISTORY ==========
  static Future<bool> clearAllSearchHistory({
    required String userId,
  }) async {
    final endpoint = '/search/history/all/clear?user_id=$userId';
    final response = await sendRequest(method: 'DELETE', endpoint: endpoint);

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to clear search history: ${response.body}');
    }
  }

  // ========== DELETE SINGLE SEARCH HISTORY ITEM ==========
  static Future<bool> deleteSearchHistoryItem({
    required String historyId,
    required String userId,
  }) async {
    print('📡 [SearchService] → Deleting search history item');
    print('   → historyId: $historyId');
    print('   → userId: $userId');

    final endpoint = '/search/history/$historyId?user_id=$userId';
    print('   → endpoint: $endpoint');

    final response = await sendRequest(method: 'DELETE', endpoint: endpoint);

    print('📡 [SearchService] Response status: ${response.statusCode}');
    print('📡 [SearchService] Response body: ${response.body}');

    if (response.statusCode == 200) {
      print('✅ [SearchService] Deletion successful!');
      return true;
    } else {
      print('❌ [SearchService] Deletion failed!');
      throw Exception('Failed to delete search history item: ${response.body}');
    }
  }

}
