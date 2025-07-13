class Episode {
  final int episodeNum;
  final String title;
  final int streamId;
  final String streamUrl;
  final DateTime? added;

  Episode({
    required this.episodeNum,
    required this.title,
    required this.streamId,
    required this.streamUrl,
    this.added,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      episodeNum: json['episode_num'] ?? 0,
      title: json['title'] ?? '',
      streamId: json['stream_id'] ?? 0,
      streamUrl: json['stream_url'] ?? '',
      added: json['added'] != null ? DateTime.tryParse(json['added']) : null,
    );
  }
}

class Season {
  final int seasonNumber;
  final List<Episode> episodes;

  Season({required this.seasonNumber, required this.episodes});

  factory Season.fromJson(Map<String, dynamic> json) {
    var episodesList = <Episode>[];
    if (json['episodes'] != null) {
      episodesList = List<Map<String, dynamic>>.from(json['episodes'])
          .map((e) => Episode.fromJson(e))
          .toList();
    }
    return Season(
      seasonNumber: json['season_number'] ?? 0,
      episodes: episodesList,
    );
  }
}

class Series {
  final String? id;
  final int seriesId;
  final String name;
  final String? cover;
  final String? plot;
  final List<String> cast;
  final String? director;
  final List<String> genre;
  final DateTime? releaseDate;
  final double? rating;
  final String? trailer;
  final int? episodeRunTime;
  final String? categoryId;
  final String? categoryName;
  final String? streamUrl;
  final List<Season> seasons;

  Series({
    this.id,
    required this.seriesId,
    required this.name,
    this.cover,
    this.plot,
    this.cast = const [],
    this.director,
    this.genre = const [],
    this.releaseDate,
    this.rating,
    this.trailer,
    this.episodeRunTime,
    this.categoryId,
    this.categoryName,
    this.streamUrl,
    this.seasons = const [],
  });

  factory Series.fromJson(Map<String, dynamic> json) {
    var seasonsList = <Season>[];
    if (json['seasons'] != null) {
      seasonsList = List<Map<String, dynamic>>.from(json['seasons'])
          .map((s) => Season.fromJson(s))
          .toList();
    }

    return Series(
      id: json['_id']?.toString(),
      seriesId: json['series_id'] ?? 0,
      name: json['name'] ?? '',
      cover: json['cover'],
      plot: json['plot'],
      cast: List<String>.from(json['cast'] ?? []),
      director: json['director'],
      genre: List<String>.from(json['genre'] ?? []),
      releaseDate:
          json['release_date'] != null ? DateTime.tryParse(json['release_date']) : null,
      rating: (json['rating'] != null) ? json['rating'].toDouble() : null,
      trailer: json['trailer'],
      episodeRunTime: json['episode_run_time'],
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      streamUrl: json['stream_url'],
      seasons: seasonsList,
    );
  }
}
