import 'package:upcomes_tv_app/models/plan_model.dart';

class UserSubscription {
  final String id; // subscription id
  final Plan plan; // comes from embedded "package"
  final double amountPaid; // taken from plan.price
  final DateTime startDate;
  final DateTime expiryDate;
  final String status;
  final bool isFreeTrial;
  final DateTime? trialEndDate;

  UserSubscription({
    required this.id,
    required this.plan,
    required this.amountPaid,
    required this.startDate,
    required this.expiryDate,
    required this.status,
    this.isFreeTrial = false,
    this.trialEndDate,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    final package = json['package'] ?? {};

    return UserSubscription(
      id: json['_id'] as String,
      plan: Plan.fromJson(package),
      amountPaid: (package['price'] as num).toDouble(),
      startDate: DateTime.parse(json['start_date']),
      expiryDate: DateTime.parse(json['end_date']),
      status: json['status'] as String,
      isFreeTrial: package['is_free_trial'] as bool? ?? false,
      trialEndDate: package['interval'] == 'trial'
          ? DateTime.parse(json['end_date'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'plan': plan.toJson(),
      'amountPaid': amountPaid,
      'startDate': startDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'status': status,
      'isFreeTrial': isFreeTrial,
      'trialEndDate': trialEndDate?.toIso8601String(),
    };
  }
}
