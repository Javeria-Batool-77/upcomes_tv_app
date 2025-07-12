// lib/models/continue_watching_model.dart
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';

class ContinueWatchingItem {
  final String contentId;
  final BasicContent content;
  final String streamUrl;
  final double progress;
  final double duration;
  final DateTime lastWatched;

  ContinueWatchingItem({
    required this.contentId,
    required this.content,
    required this.streamUrl,
    required this.progress,
    required this.duration,
    required this.lastWatched,
  });

  factory ContinueWatchingItem.fromJson(Map<String, dynamic> json) {
    return ContinueWatchingItem(
      contentId: json['content_id'] ?? '',
      content: BasicContent.fromJson(json['content'] ?? {}),
      streamUrl: json['stream_url'] ?? '',
      progress: (json['progress'] ?? 0).toDouble(),
      duration: (json['duration'] ?? 0).toDouble(),
      lastWatched: DateTime.tryParse(json['last_watched'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content_id': contentId,
      'content': content.toJson(),
      'stream_url': streamUrl,
      'progress': progress,
      'duration': duration,
      'last_watched': lastWatched.toIso8601String(),
    };
  }
}
