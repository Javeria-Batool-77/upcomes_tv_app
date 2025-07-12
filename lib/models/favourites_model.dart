class Favourite {
  final String id; // MongoDB document ID (_id)
  final String userId;
  final String contentId;
  final String name;
  final String image;
  final String contentType; // "movie", "series", or "channel"
  final bool isFavourite;

  Favourite({
    required this.id,
    required this.userId,
    required this.contentId,
    required this.name,
    required this.image,
    required this.contentType,
    required this.isFavourite,
  });

  factory Favourite.fromJson(Map<String, dynamic> json) {
    return Favourite(
      id: json['_id'] ?? '',
      userId: json['user_id'] ?? '',
      contentId: json['content_id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      contentType: json['content_type'] ?? 'unknown',
      isFavourite: json['is_favorite'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user_id': userId,
      'content_id': contentId,
      'name': name,
      'image': image,
      'content_type': contentType,
      'is_favorite': isFavourite,
    };
  }
}
