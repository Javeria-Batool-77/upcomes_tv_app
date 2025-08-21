import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_bloc.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_event.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_state.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';
import 'package:upcomes_tv_app/widgets/video_player_widget.dart';

class SeriesDetailScreen extends StatelessWidget {
  final String id;
  final String type;

  const SeriesDetailScreen({Key? key, required this.id, required this.type})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: BlocProvider.of<SeriesDetailBloc>(context)..add(LoadSeriesDetail(id)),
      child: SeriesDetailView(seriesId: id, contentType: type),
    );
  }
}

class SeriesDetailView extends StatefulWidget {
  final String seriesId;
  final String contentType;

  const SeriesDetailView({Key? key, required this.seriesId, required this.contentType})
      : super(key: key);

  @override
  _SeriesDetailViewState createState() => _SeriesDetailViewState();
}

class _SeriesDetailViewState extends State<SeriesDetailView>
    with SingleTickerProviderStateMixin {
  Series? series;
  Season? selectedSeason;
  bool _isPlayerActive = false;
  TabController? _tabController;

  Color get primary => Theme.of(context).primaryColor;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _initTabs(List<Season> seasons) {
    _tabController?.dispose();
    _tabController = TabController(length: seasons.length, vsync: this);
    _tabController!.addListener(() {
      if (!_tabController!.indexIsChanging) {
        setState(() => _isPlayerActive = false);
        context.read<SeriesDetailBloc>().add(
              SelectSeason(seasons[_tabController!.index].seasonNumber),
            );
      }
    });
  }

  String _runtimeValue(int? runtime) {
    if (runtime == null || runtime == 0) return "---";
    return "$runtime min";
  }

  String _directorValue(String? director) {
    if (director == null || director.trim().isEmpty) return "N/A";
    return director;
  }

  String _genreValue(List<String> genre) {
    if (genre.isEmpty) return "N/A";
    return genre.join(", ");
  }

  Widget _posterPreview(String? imageUrl) {
    return Stack(
      fit: StackFit.expand,
      children: [
        (imageUrl != null && imageUrl.isNotEmpty)
            ? Image.network(imageUrl, fit: BoxFit.cover)
            : Container(color: Colors.black26),
        Center(
          child: Icon(Icons.play_circle_fill_rounded,
              color: Colors.white.withOpacity(0.95), size: 82),
        ),
      ],
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primary.withOpacity(0.95)),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const Spacer(),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.white.withOpacity(0.95), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<SeriesDetailBloc, SeriesDetailState>(
          listener: (context, state) {
            if (state.status == SeriesDetailStatus.loaded) {
              series = state.series;
              selectedSeason = state.selectedSeason;
              if (_tabController == null && series!.seasons.isNotEmpty) {
                _initTabs(series!.seasons);
              }
              setState(() {});
            }
          },
          builder: (context, state) {
            if (series == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final isFavorite = state.isFavorite;
            final userId = state.userId ?? '';
            final firstEpisodeUrl = selectedSeason?.episodes.isNotEmpty ?? false
                ? selectedSeason!.episodes.first.streamUrl
                : '';

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  automaticallyImplyLeading: true,
                  backgroundColor: Colors.black,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        _isPlayerActive && firstEpisodeUrl.isNotEmpty
                            ? VideoPlayerWidget(
                                url: firstEpisodeUrl,
                                posterUrl: series!.cover ?? '',
                                userId: userId,
                                contentId: series!.id ?? '',
                                isLive: false,
                              )
                            : GestureDetector(
                                onTap: () => setState(() => _isPlayerActive = true),
                                child: _posterPreview(series!.cover),
                              ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// TITLE + RATING + HEART
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                series!.name,
                                style: const TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                            if (series!.rating != null)
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 20),
                                  const SizedBox(width: 4),
                                  Text("${series!.rating}",
                                      style: const TextStyle(color: Colors.white)),
                                ],
                              ),
                            const SizedBox(width: 12),

                            /// HEART HERE ❤️
                            GestureDetector(
                              onTap: () => context.read<SeriesDetailBloc>().add(const ToggleFavorite()),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFavorite ? primary : Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        /// DETAILS CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: primary.withOpacity(0.25), width: 1),
                          ),
                          child: Column(
                            children: [
                              detailRow("Category", series!.categoryName ?? "N/A",
                                  Icons.category_outlined),
                              detailRow("Genre", _genreValue(series!.genre),
                                  Icons.movie_outlined),
                              detailRow(
                                  "Release",
                                  series!.releaseDate
                                          ?.toLocal()
                                          .toString()
                                          .split(' ')
                                          .first ??
                                      "N/A",
                                  Icons.calendar_month_outlined),
                              detailRow("Total Seasons", "${series!.seasons.length}",
                                  Icons.format_list_numbered),
                              detailRow("Episode Runtime",
                                  _runtimeValue(series!.episodeRunTime),
                                  Icons.timer_outlined),
                              detailRow("Director", _directorValue(series!.director),
                                  Icons.person_outline_rounded),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        /// CAST SECTION (MOVED OUT OF CARD)
                        if (series!.cast.isNotEmpty) ...[
                          Text("Cast",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white.withOpacity(0.95))),
                          const SizedBox(height: 8),
                          Text(series!.cast.join(", "),
                              style: TextStyle(color: Colors.white70, height: 1.35)),
                          const SizedBox(height: 30),
                        ],

                        /// PLOT
                        Text("Plot",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withOpacity(0.95))),
                        const SizedBox(height: 8),
                        Text(series!.plot?.isNotEmpty == true
                            ? series!.plot!
                            : "No plot information available.",
                            style: TextStyle(color: Colors.white70, height: 1.35)),

                        const SizedBox(height: 30),

                        if (_tabController != null && series!.seasons.isNotEmpty)
                          TabBar(
                            controller: _tabController,
                            isScrollable: true,
                            labelColor: primary,
                            unselectedLabelColor: Colors.white70,
                            indicatorColor: primary,
                            tabs: series!.seasons
                                .map((s) => Tab(text: "Season ${s.seasonNumber}"))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),

                if (selectedSeason != null)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final episode = selectedSeason!.episodes[index];
                        return ListTile(
                          leading: Image.network(
                            series!.cover ?? '',
                            width: 80,
                            fit: BoxFit.cover,
                          ),
                          title: Text(
                            "Episode ${episode.episodeNum}: ${episode.title}",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  backgroundColor: Colors.black,
                                  body: SafeArea(
                                    child: VideoPlayerWidget(
                                      url: episode.streamUrl,
                                      posterUrl: series!.cover,
                                      userId: userId,
                                      contentId: series!.id ?? '',
                                      isLive: false,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: selectedSeason!.episodes.length,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
