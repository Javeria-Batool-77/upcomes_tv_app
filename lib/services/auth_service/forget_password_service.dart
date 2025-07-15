import 'dart:convert';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';

class ForgetPasswordService {
  /// Calls backend `/api/password/forgot`
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    final response = await sendRequest(
      method: 'POST',
      endpoint: '/password/forgot',
      body: {"email": email},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed with ${response.statusCode}: ${response.body}");
    }
  }

}
