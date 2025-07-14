// lib/services/payment_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  final String baseUrl = "http://10.0.2.2:8000/payment";

  Future<List<dynamic>> getPackages(String userId) async {
    final response =
        await http.get(Uri.parse("$baseUrl/packages?user_id=$userId"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          "Failed to fetch packages: ${response.statusCode} ${response.body}");
    }
  }

  Future<String> createCheckoutSession(String packageId, String userId) async {
    final url = Uri.parse("$baseUrl/create-checkout-session");
    final body = jsonEncode({"package_id": packageId, "user_id": userId});
    final response = await http.post(url,
        headers: {"Content-Type": "application/json"}, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["checkout_url"];
    } else {
      throw Exception(
          "Failed to create checkout session: ${response.statusCode} ${response.body}");
    }
  }

  /// Single method for subscription fetch (by userId)
  Future<Map<String, dynamic>?> getActiveSubscription(String userId) async {
    print("📡 [PaymentService] Fetching active subscription for userId: $userId");
    final response = await http.get(Uri.parse("$baseUrl/subscription/$userId"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.isEmpty) return null;
      return data;
    } else {
      throw Exception(
          "Failed to fetch subscription: ${response.statusCode} ${response.body}");
    }
  }

  /// ✅ Corrected cancel subscription
  Future<String> cancelSubscription(String userId, String subscriptionId) async {
    print("📡 [PaymentService] Cancelling subscription for userId: $userId, subscriptionId: $subscriptionId");
    final url = Uri.parse("$baseUrl/cancel-subscription");
    final body = jsonEncode({
      "user_id": userId,
      "subscription_id": subscriptionId,
    });

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["message"] ?? "Subscription cancelled successfully";
    } else {
      throw Exception(
          "Failed to cancel subscription: ${response.statusCode} ${response.body}");
    }
  }

  /// ✅ Corrected update subscription
  Future<String> updateSubscription(
      String userId, String subscriptionId, String newPackageId) async {
    print("📡 [PaymentService] Updating subscription for userId: $userId, subscriptionId: $subscriptionId → newPackageId: $newPackageId");
    final url = Uri.parse("$baseUrl/update-subscription");
    final body = jsonEncode({
      "user_id": userId,
      "subscription_id": subscriptionId,
      "new_package_id": newPackageId,
    });

    final response = await http.patch(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["message"] ?? "Subscription updated successfully";
    } else {
      throw Exception(
          "Failed to update subscription: ${response.statusCode} ${response.body}");
    }
  }
}


