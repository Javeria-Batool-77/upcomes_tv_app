import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_bloc.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_event.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_state.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/widgets/video_player_widget.dart';

class SeriesDetailScreen extends StatelessWidget {
  final String id;
  final String type;

  const SeriesDetailScreen({
    Key? key,
    required this.id,
    required this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SeriesDetailBloc(contentService: ContentService())
        ..add(LoadSeriesDetail(id)),
      child: SeriesDetailView(seriesId: id, contentType: type),
    );
  }
}

class SeriesDetailView extends StatefulWidget {
  final String seriesId;
  final String contentType;

  const SeriesDetailView({
    Key? key,
    required this.seriesId,
    required this.contentType,
  }) : super(key: key);

  @override
  State<SeriesDetailView> createState() => _SeriesDetailViewState();
}

class _SeriesDetailViewState extends State<SeriesDetailView>
    with SingleTickerProviderStateMixin {
  Series? series;
  Season? selectedSeason;
  TabController? _tabController;
  
  // 1. NEW STATE: Control when the video player is active
  bool _isPlayerActive = false;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _initializeTabs(List<Season> seasons) {
    // Only initialize if not already done or if the list size changes
    if (_tabController == null || _tabController!.length != seasons.length) {
      _tabController?.dispose();
      _tabController = TabController(length: seasons.length, vsync: this);
      _tabController!.addListener(() {
        if (!_tabController!.indexIsChanging) {
          // Reset player state to poster when season changes
          setState(() {
            _isPlayerActive = false;
          });
          context
              .read<SeriesDetailBloc>()
              .add(SelectSeason(seasons[_tabController!.index].seasonNumber));
        }
      });
    }
  }

  // 2. HELPER: Build the poster image with a play button overlay
  Widget _buildPosterWithPlayButton(String? imageUrl) {
    final Widget posterImage = (imageUrl != null && imageUrl.isNotEmpty)
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.broken_image, size: 80, color: Colors.grey)),
          )
        : Container(color: Colors.black12);

    return Stack(
      fit: StackFit.expand,
      children: [
        posterImage,
        // Optional: Overlay for subtle effect
        Container(
          color: Colors.black.withOpacity(0.3),
        ),
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6), // Background for the play button
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8.0),
            child: const Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 60, // Large play icon
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<SeriesDetailBloc, SeriesDetailState>(
          listener: (context, state) {
            if (state.status == SeriesDetailStatus.loaded) {
              // Re-check and potentially re-initialize tabs
              if (series == null || series!.seasons.length != state.series!.seasons.length) {
                _initializeTabs(state.series!.seasons);
              }
              
              // Only update series/season if they are different to prevent unnecessary rebuilds
              if (series != state.series || selectedSeason != state.selectedSeason) {
                setState(() {
                  series = state.series;
                  selectedSeason = state.selectedSeason;
                  // If season changes, reset the player to poster
                  _isPlayerActive = false; 
                });
              }
            }
          },
          builder: (context, state) {
            if (state.status == SeriesDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == SeriesDetailStatus.error) {
              return Center(
                child: Text(state.errorMessage ?? 'Failed to load series.'),
              );
            }
            if (series == null) return const SizedBox.shrink();

            final userId = state.userId ?? '';

            // Get the URL for the first episode of the selected season
            final firstEpisodeUrl = (selectedSeason != null &&
                        selectedSeason!.episodes.isNotEmpty)
                ? selectedSeason!.episodes.first.streamUrl
                : '';

            return CustomScrollView(
              slivers: [
                // ✅ Poster + Player Section
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  automaticallyImplyLeading: true,
                  backgroundColor: Colors.black,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: EdgeInsets.zero,
                    centerTitle: true,
                    background: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_isPlayerActive && firstEpisodeUrl.isNotEmpty)
                            // 3. Conditional: Show VideoPlayerWidget when active
                            VideoPlayerWidget(
                              url: firstEpisodeUrl,
                              posterUrl: series!.cover ?? '',
                              userId: userId,
                              contentId: series!.id ?? '', // Using series ID as requested
                              isLive: false,
                            )
                          else
                            // 4. Conditional: Show Poster with Play Button
                            InkWell(
                              onTap: () {
                                if (firstEpisodeUrl.isNotEmpty) {
                                  setState(() {
                                    _isPlayerActive = true;
                                  });
                                } else {
                                  // Optional feedback if no stream URL is found
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('No episode stream URL found to play.')),
                                  );
                                }
                              },
                              child: _buildPosterWithPlayButton(series!.cover),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ... (rest of the series info and episodes list remains the same)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          series!.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        if (series!.rating != null)
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text('${series!.rating}'),
                            ],
                          ),
                        const SizedBox(height: 10),
                        if ((series!.genre).isNotEmpty)
                          Text('Genres: ${series!.genre.join(', ')}'),
                        const SizedBox(height: 10),
                        if ((series!.director ?? '').isNotEmpty)
                          Text('Director: ${series!.director}'),
                        const SizedBox(height: 10),
                        if ((series!.cast).isNotEmpty)
                          Text('Cast: ${series!.cast.join(', ')}'),
                        const SizedBox(height: 20),
                        // ✅ Seasons TabBar
                        if (series!.seasons.isNotEmpty && _tabController != null)
                          TabBar(
                            controller: _tabController,
                            isScrollable: true,
                            labelColor:
                                Theme.of(context).colorScheme.primary,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor:
                                Theme.of(context).colorScheme.primary,
                            tabs: series!.seasons
                                .map((s) => Tab(
                                        text: 'Season ${s.seasonNumber}'))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),

                // ✅ Episodes List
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
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.movie, size: 40),
                          ),
                          title: Text(
                            'Episode ${episode.episodeNum}: ${episode.title}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: const Text(
                            'Tap to play this episode',
                            style: TextStyle(color: Colors.grey),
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
                                      posterUrl: series!.cover ?? '',
                                      userId: userId,
                                      // IMPORTANT: The contentId here uses the Series ID 
                                      // since there is no Episode ID in your model.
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