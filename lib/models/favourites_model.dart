// lib/models/favourites_model.dart

// --- Lightweight Model for the Favorites List View (Projection) ---
// This corresponds to the data fetched by the optimized /content endpoint.
// It contains the minimum necessary fields for display.
class FavoriteContentProjection {
  final String? id; // MongoDB ObjectId, though not explicitly returned in backend projection, we can use it if available
  final String contentId;
  final String name;
  final String? streamIcon; // Used for Movie and Channel
  final String? cover; // Used for Series
  final String streamType; // 'movie', 'series', or 'channel'
  final String favoriteId;
  final DateTime addedAt;
  final bool isFavorite;

  FavoriteContentProjection({
    this.id,
    required this.contentId,
    required this.name,
    this.streamIcon,
    this.cover,
    required this.streamType,
    required this.favoriteId,
    required this.addedAt,
    this.isFavorite = true,
  });

  factory FavoriteContentProjection.fromJson(Map<String, dynamic> json) {
    // Determine the icon/cover based on content type
    String? icon;
    String? coverImage;

    if (json['stream_type'] == 'series') {
      coverImage = json['cover'];
    } else {
      icon = json['stream_icon'];
    }
    
    // The backend merges the Favorite metadata (favorite_id, added_at) with the content projection.
    return FavoriteContentProjection(
      // Note: We don't get the content's Mongo _id, but we get the name/type
      contentId: json['content_id'] as String,
      name: json['name'] as String,
      streamIcon: icon,
      cover: coverImage,
      streamType: json['stream_type'] as String,
      favoriteId: json['favorite_id'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
      isFavorite: json['is_favorite'] as bool,
    );
  }
}

// --- Wrapper Model for the /favorites/{user_id}/content Response ---
class FavoriteListResponse {
  final String userId;
  final String contentType;
  final int count;
  final List<FavoriteContentProjection> content;

  FavoriteListResponse({
    required this.userId,
    required this.contentType,
    required this.count,
    required this.content,
  });

  factory FavoriteListResponse.fromJson(Map<String, dynamic> json) {
    var contentList = json['content'] as List;
    List<FavoriteContentProjection> contentData = contentList
        .map((i) => FavoriteContentProjection.fromJson(i))
        .toList();

    return FavoriteListResponse(
      userId: json['user_id'] as String,
      contentType: json['content_type'] as String,
      count: json['count'] as int,
      content: contentData,
    );
  }
}