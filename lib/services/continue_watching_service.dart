// lib/services/continue_watching_service.dart
import 'dart:convert';
import '../models/continue_watching_model.dart';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class ContinueWatchingService {
  static const String basePath = "/continue";

  // Save or update progress
  static Future<bool> saveProgress({
    required String userId,
    required String contentId,
    required double progress,
    required double duration,
  }) async {
    final response = await sendRequest(
      method: 'POST',
      endpoint: '$basePath/save',
      body: {
        'user_id': userId,
        'content_id': contentId,
        'progress': progress,
        'duration': duration,
      },
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print("❌ Error saving progress: ${response.body}");
      return false;
    }
  }

  // Get all continue watching items for user
  static Future<List<ContinueWatchingItem>> getUserContinueWatching(String userId) async {
    final response = await sendRequest(
      method: 'GET',
      endpoint: '$basePath/$userId',
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final list = data['continue_watching'] as List;
      return list.map((e) => ContinueWatchingItem.fromJson(e)).toList();
    } else {
      print("❌ Error fetching continue watching: ${response.body}");
      return [];
    }
  }

  // Remove an item manually
  static Future<bool> removeItem(String userId, String contentId) async {
    final response = await sendRequest(
      method: 'DELETE',
      endpoint: '$basePath/$userId/$contentId',
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print("❌ Error removing item: ${response.body}");
      return false;
    }
  }
}
