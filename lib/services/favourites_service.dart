// lib/services/favourites_service.dart

import 'dart:convert';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';

class FavoriteService {
  static const String _favoritesBase = '/favorites'; // Assuming your routes start with /favorites

  /// Fetches the optimized list of user favorites (name, icon/cover).
  Future<FavoriteListResponse> getFavoriteContent(
    String userId, {
    String? contentType,
  }) async {
    String endpoint = '$_favoritesBase/$userId/content';
    if (contentType != null) {
      endpoint += '?content_type=$contentType';
    }

    try {
      final response = await sendRequest(
        method: 'GET',
        endpoint: endpoint,
        isAuthRequired: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return FavoriteListResponse.fromJson(data);
      } else {
        // Handle server-side errors (e.g., 404, 500)
        throw Exception('Failed to load favorites: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network or token errors
      throw Exception('Error fetching favorite list: $e');
    }
  }

  /// Toggles the favorite status of a content item (Add/Remove).
  Future<Map<String, dynamic>> toggleFavoriteStatus({
    required String userId,
    required String contentId,
    required String contentType, // 'movie', 'series', or 'channel'
  }) async {
    const String endpoint = '$_favoritesBase/toggle';

    final body = {
      'user_id': userId,
      'content_id': contentId,
      'content_type': contentType,
    };

    try {
      final response = await sendRequest(
        method: 'PUT',
        endpoint: endpoint,
        body: body,
        isAuthRequired: true,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['detail'] ?? 'Failed to toggle favorite status.');
      }
    } catch (e) {
      throw Exception('Error toggling favorite: $e');
    }
  }
}