import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';

class WatchHistoryItem {
  final String historyId;
  final DateTime watchedAt;
  final double progress;
  final BasicContent content;

  WatchHistoryItem({
    required this.historyId,
    required this.watchedAt,
    required this.progress,
    required this.content,
  });

  factory WatchHistoryItem.fromJson(Map<String, dynamic> json) {
    return WatchHistoryItem(
      historyId: json['history_id'] ?? '',
      watchedAt: DateTime.tryParse(json['watched_at'] ?? '') ?? DateTime.now(),
      progress: (json['progress'] ?? 0).toDouble(),
      content: BasicContent.fromJson(json['content'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'history_id': historyId,
      'watched_at': watchedAt.toIso8601String(),
      'progress': progress,
      'content': content.toJson(),
    };
  }
}
