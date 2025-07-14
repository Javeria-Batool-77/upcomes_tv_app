import 'dart:convert';
import '../models/watch_history_model.dart';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class WatchHistoryService {
  static const String basePath = "/watch_history";

  // ➕ Add an entry to watch history (only added if completed or live channel)
  static Future<Map<String, dynamic>> addWatchHistory({
    required String userId,
    required String contentId,
    required double progress,
    required double duration,
  }) async {
    final response = await sendRequest(
      method: 'POST',
      endpoint: '$basePath/',
      body: {
        'user_id': userId,
        'content_id': contentId,
        'progress': progress,
        'duration': duration,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data; // returns {"status": "...", "id": "..."} or {"status": "skipped"}
    } else {
      print("❌ Error adding watch history: ${response.body}");
      return {'status': 'error', 'message': response.body};
    }
  }

  // 📜 Fetch user watch history list
  static Future<List<WatchHistoryItem>> getUserWatchHistory(String userId, {int limit = 20}) async {
    final response = await sendRequest(
      method: 'GET',
      endpoint: '$basePath/$userId?limit=$limit',
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final list = data['history'] as List;
      return list.map((e) => WatchHistoryItem.fromJson(e)).toList();
    } else {
      print("❌ Error fetching watch history: ${response.body}");
      return [];
    }
  }

  // ❌ Remove one item from history
  static Future<bool> deleteHistoryItem(String historyId) async {
    final response = await sendRequest(
      method: 'DELETE',
      endpoint: '$basePath/$historyId',
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print("❌ Error deleting history item: ${response.body}");
      return false;
    }
  }

  // 🧹 Clear all history for a user
  static Future<bool> clearUserHistory(String userId) async {
    final response = await sendRequest(
      method: 'DELETE',
      endpoint: '$basePath/clear/$userId',
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print("❌ Error clearing watch history: ${response.body}");
      return false;
    }
  }
}
