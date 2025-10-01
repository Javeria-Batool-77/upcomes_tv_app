// lib/services/auth_service/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:upcomes_tv_app/storage/token_storage.dart';

// Use localhost for emulators, change to your server IP for physical devices
const baseUrl = 'http://10.0.2.2:8000';

Future<http.Response> sendRequest({
  required String method,
  required String endpoint,
  Map<String, String>? headers,
  dynamic body,
  bool retry = true,
  bool isAuthRequired = true, // ➕ Added a new parameter
}) async {
  String? accessToken;
  if (isAuthRequired) {
    accessToken = await getAccessToken();
  }
  
  Map<String, String> authHeaders = {
    'Content-Type': 'application/json',
    ...?headers,
  };
  
  // ➕ Add Authorization header only if it's required and a token exists
  if (accessToken != null) {
    authHeaders['Authorization'] = 'Bearer $accessToken';
  }

  Uri url = Uri.parse('$baseUrl$endpoint');

  http.Response response;

  switch (method) {
    case 'POST':
      response = await http.post(url, headers: authHeaders, body: jsonEncode(body));
      break;
    case 'GET':
      response = await http.get(url, headers: authHeaders);
      break;
    case 'PUT':
      response = await http.put(url, headers: authHeaders, body: jsonEncode(body));
      break;
    case 'DELETE':
      response = await http.delete(url, headers: authHeaders);
      break;
    default:
      throw Exception('Method not implemented');
  }

  // 🔁 Handle 401 and refresh token if needed
  if (response.statusCode == 401 && retry) {
    final refreshSuccess = await refreshAccessToken();
    if (refreshSuccess) {
      // Retry the request ONCE with new token
      return sendRequest(
        method: method,
        endpoint: endpoint,
        headers: headers,
        body: body,
        retry: false,
        isAuthRequired: isAuthRequired,
      );
    } else {
      throw Exception('Session expired. Please login again.');
    }
  }

  return response;
}

Future<bool> refreshAccessToken() async {
  String? refreshToken = await getRefreshToken();
  if (refreshToken == null) return false;

  final res = await http.post(
    Uri.parse('$baseUrl/auth/refresh'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'refresh_token': refreshToken}),
  );

  if (res.statusCode == 200) {
    final data = jsonDecode(res.body);
    await saveTokens(data['access_token'], data['refresh_token']);
    return true;
  }

  await clearTokens(); // cleanup on failure
  return false;
}