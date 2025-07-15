// lib/services/auth_service/profile_service.dart

import 'dart:convert';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class ProfileService {
  /// Fetches the authenticated user's profile.
  /// GET /auth/me
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await sendRequest(
        method: 'GET',
        endpoint: '/auth/me',
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to fetch profile: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Updates the authenticated user's profile (name or password).
  /// PUT /profile/update
  Future<Map<String, dynamic>?> updateProfile({String? name, String? password}) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name;
    if (password != null) body['password'] = password;

    if (body.isEmpty) return null;

    try {
      final response = await sendRequest(
        method: 'PUT',
        endpoint: '/profile/update',
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to update profile: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }
}
