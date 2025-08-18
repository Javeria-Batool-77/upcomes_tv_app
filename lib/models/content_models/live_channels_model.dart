class LiveChannel {
  final String? id;
  final int streamId;
  final String name;
  final String streamType;
  final String? streamIcon;
  final String? streamUrl;
  final String? epgChannelId;
  final String? categoryId;
  final String? categoryName;
  final bool isAdult;
  final int? tvArchive;
  final int? tvArchiveDuration;
  final String? directSource;
  final DateTime? added;
  final DateTime? lastUpdated;

  LiveChannel({
    this.id,
    required this.streamId,
    required this.name,
    required this.streamType,
    this.streamIcon,
    this.streamUrl,
    this.epgChannelId,
    this.categoryId,
    this.categoryName,
    this.isAdult = false,
    this.tvArchive,
    this.tvArchiveDuration,
    this.directSource,
    this.added,
    this.lastUpdated,
  });

  factory LiveChannel.fromJson(Map<String, dynamic> json) {
    return LiveChannel(
      id: json['_id']?.toString(),
      streamId: json['stream_id'] ?? 0,
      name: json['name'] ?? '',
      streamType: json['stream_type'] ?? 'live',
      streamIcon: json['stream_icon'],
      streamUrl: json['stream_url'],
      epgChannelId: json['epg_channel_id'],
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      isAdult: json['is_adult'] ?? false,
      tvArchive: json['tv_archive'],
      tvArchiveDuration: json['tv_archive_duration'],
      directSource: json['direct_source'],
      added: json['added'] != null ? DateTime.tryParse(json['added']) : null,
      lastUpdated: json['last_updated'] != null ? DateTime.tryParse(json['last_updated']) : null,
    );
  }
}
