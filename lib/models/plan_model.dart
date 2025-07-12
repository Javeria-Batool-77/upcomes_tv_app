class Plan {
  final String id;
  final double price;
  final String period; // derived from backend "interval"
  final String description;
  final List<String> features;
  final bool isFreeTrial;
  final int? trialDurationDays;

  const Plan({
    required this.id,
    required this.price,
    required this.period,
    required this.description,
    required this.features,
    this.isFreeTrial = false,
    this.trialDurationDays,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['_id'] ?? json['id'], // support both cases
      price: (json['price'] as num).toDouble(),
      period: _mapIntervalToPeriod(json['interval']),
      description: json['description'] ?? '',
      features: List<String>.from(json['features'] ?? []),
      isFreeTrial: json['is_free_trial'] ?? false,
      trialDurationDays: json['trial_duration_days'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'price': price,
      'period': period,
      'description': description,
      'features': features,
      'isFreeTrial': isFreeTrial,
      'trialDurationDays': trialDurationDays,
    };
  }

  static String _mapIntervalToPeriod(String interval) {
    switch (interval) {
      case 'month':
        return '/mo';
      case 'year':
        return '/yr';
      case 'trial':
        return '';
      default:
        return '';
    }
  }
}
