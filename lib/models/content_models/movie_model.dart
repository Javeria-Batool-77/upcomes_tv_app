class Movie {
  final String? id;
  final String name;
  final int streamId;
  final String streamType;
  final String? streamIcon;
  final String? streamUrl;
  final double? rating;
  final String? trailer;
  final String? categoryId;
  final String? categoryName;
  final String? containerExtension;
  final bool isAdult;
  final DateTime? added;
  final DateTime? lastUpdated;

  Movie({
    this.id,
    required this.name,
    required this.streamId,
    required this.streamType,
    this.streamIcon,
    this.streamUrl,
    this.rating,
    this.trailer,
    this.categoryId,
    this.categoryName,
    this.containerExtension,
    this.isAdult = false,
    this.added,
    this.lastUpdated,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['_id']?.toString(),
      name: json['name'] ?? '',
      streamId: json['stream_id'] ?? 0,
      streamType: json['stream_type'] ?? 'movie',
      streamIcon: json['stream_icon'],
      streamUrl: json['stream_url'],
      rating: (json['rating'] != null) ? json['rating'].toDouble() : null,
      trailer: json['trailer'],
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      containerExtension: json['container_extension'],
      isAdult: json['is_adult'] ?? false,
      added: json['added'] != null ? DateTime.tryParse(json['added']) : null,
      lastUpdated: json['last_updated'] != null ? DateTime.tryParse(json['last_updated']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'stream_id': streamId,
      'stream_type': streamType,
      'stream_icon': streamIcon,
      'stream_url': streamUrl,
      'rating': rating,
      'trailer': trailer,
      'category_id': categoryId,
      'category_name': categoryName,
      'container_extension': containerExtension,
      'is_adult': isAdult,
      'added': added?.toIso8601String(),
      'last_updated': lastUpdated?.toIso8601String(),
    };
  }
}
