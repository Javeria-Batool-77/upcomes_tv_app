// lib/services/auth_service.dart
import 'dart:convert';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';
import 'package:upcomes_tv_app/storage/token_storage.dart';

class AuthService {
  final String _authBaseUrl = "/auth";

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await sendRequest(
        method: 'POST',
        endpoint: '$_authBaseUrl/register',
        body: {"name": name, "email": email, "password": password},
        isAuthRequired: false,
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": jsonDecode(response.body)["msg"] ??
              "Account created! Please verify via email."
        };
      } else {
        return {
          "success": false,
          "message": jsonDecode(response.body)["detail"] ?? "Registration failed."
        };
      }
    } catch (_) {
      return {"success": false, "message": "An error occurred during registration."};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await sendRequest(
        method: 'POST',
        endpoint: '$_authBaseUrl/login',
        body: {"email": email, "password": password},
        isAuthRequired: false,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveTokens(data["access_token"], data["refresh_token"]);

        return {
          "success": true,
          "message": "Login successful!",
          "userId": data["user"]["id"],
          "accessToken": data["access_token"],
        };
      } else if (response.statusCode == 403) {
        return {"success": false, "message": "Email not verified. Please check inbox."};
      } else {
        return {
          "success": false,
          "message": jsonDecode(response.body)["detail"] ?? "Login failed."
        };
      }
    } catch (_) {
      return {"success": false, "message": "An error occurred during login."};
    }
  }

  Future<void> logout() async {
    await clearTokens();
  }
}
