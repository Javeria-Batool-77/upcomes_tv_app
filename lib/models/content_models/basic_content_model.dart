class BasicContent {
  final String id;
  final String name;
  final String image;
  final String type; // "movie", "series", "live_channel"
  final bool isFavourite; // added for UI handling

  BasicContent({
    required this.id,
    required this.name,
    required this.image,
    required this.type,
    this.isFavourite = false, // default false unless user favourite list says so
  });

  factory BasicContent.fromJson(Map<String, dynamic> json) {
    return BasicContent(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      image: json["stream_icon"] ?? json["cover"] ?? json["poster"] ?? "",
      type: json["stream_type"] ?? json["type"] ?? "unknown",
      isFavourite: json["is_favourite"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "stream_icon": image,
      "type": type,
      "is_favourite": isFavourite,
    };
  }

  BasicContent copyWith({bool? isFavourite}) {
    return BasicContent(
      id: id,
      name: name,
      image: image,
      type: type,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}

// This enum is being used in content_filter_button.dart
enum ContentFilter {
  all,
  movies,
  series,
  liveChannels,
}
