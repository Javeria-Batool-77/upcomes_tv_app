import 'dart:convert';
import 'package:upcomes_tv_app/models/favourites_model.dart';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class FavouriteService {
  final String _baseUrl = '/favorites';

  /// ✅ Add content to user's favorites
  /// Backend: POST /favorites/
  Future<Map<String, dynamic>> addToFavourites({
    required String userId,
    required String contentId,
    required String contentType, // "movie", "series", "channel"
  }) async {
    final response = await sendRequest(
      method: 'POST',
      endpoint: _baseUrl,
      body: {
        'user_id': userId,
        'content_id': contentId,
        'content_type': contentType,
      },
    );

    final result = json.decode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      throw Exception('Failed to add favourite: ${result['detail']}');
    }
  }

  /// ✅ Get all favorites for a user (optionally filtered by content_type)
  /// Backend: GET /favorites/{user_id}?content_type=movie|series|channel
  Future<List<Favourite>> getFavourites({
    required String userId,
    String? contentType,
  }) async {
    final query = contentType != null ? '?content_type=$contentType' : '';
    final endpoint = '$_baseUrl/$userId$query';

    final response = await sendRequest(
      method: 'GET',
      endpoint: endpoint,
    );

    final data = json.decode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> favList = data['favorites'] ?? [];
      return favList.map((json) => Favourite.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load favourites: ${data['detail']}');
    }
  }

  /// ✅ Remove a favorite by its favorite_id
  /// Backend: DELETE /favorites/{favorite_id}
  Future<Map<String, dynamic>> removeFromFavourites(String favouriteId) async {
    final response = await sendRequest(
      method: 'DELETE',
      endpoint: '$_baseUrl/$favouriteId',
    );

    final result = json.decode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      throw Exception('Failed to remove favourite: ${result['detail']}');
    }
  }
}
