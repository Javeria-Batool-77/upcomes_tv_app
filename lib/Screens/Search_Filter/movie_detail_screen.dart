import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/movie_detail_bloc/movie_detail_bloc.dart';
import 'package:upcomes_tv_app/blocs/movie_detail_bloc/movie_detail_event.dart';
import 'package:upcomes_tv_app/blocs/movie_detail_bloc/movie_detail_state.dart';
import 'package:upcomes_tv_app/models/content_models/movie_model.dart';
import 'package:upcomes_tv_app/widgets/video_player_widget.dart';

class MovieDetailScreen extends StatelessWidget {
  final String id;
  final String type;

  const MovieDetailScreen({Key? key, required this.id, required this.type})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('🎬 Opening MovieDetailScreen for ID: $id, Type: $type');

    // ✅ Use global MovieDetailBloc (with userId already set in main.dart)
    return BlocProvider.value(
      value: BlocProvider.of<MovieDetailBloc>(context)..add(LoadMovieDetail(id)),
      child: MovieDetailView(contentId: id),
    );
  }
}

class MovieDetailView extends StatefulWidget {
  final String contentId;

  const MovieDetailView({Key? key, required this.contentId}) : super(key: key);

  @override
  _MovieDetailViewState createState() => _MovieDetailViewState();
}

class _MovieDetailViewState extends State<MovieDetailView> {
  Movie? movie;
  bool _isPlayerActive = false;

  @override
  void initState() {
    super.initState();
    print('📄 MovieDetailView initialized for contentId: ${widget.contentId}');
  }

  // Poster with play button
  Widget _buildPosterWithPlayButton(String? imageUrl) {
    print('🖼 Building poster with play button for image: $imageUrl');
    final Widget posterImage = (imageUrl != null && imageUrl.isNotEmpty)
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              print('⚠️ Failed to load poster: $error');
              // ✅ Use local placeholder instead of network fallback
              return Image.asset(
                'assets/images/adaptive_logo_icon.png',
                fit: BoxFit.cover,
              );
            },
          )
        : Image.asset('assets/images/adaptive_logo_icon.png', fit: BoxFit.cover);

    return Stack(
      fit: StackFit.expand,
      children: [
        posterImage,
        Container(color: Colors.black.withOpacity(0.3)),
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8.0),
            child: const Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 60,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    print('🧱 Building MovieDetailView widget (player active: $_isPlayerActive)');

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<MovieDetailBloc, MovieDetailState>(
          listener: (context, state) {
            if (state.status == MovieDetailStatus.loaded) {
              print('✅ Movie details loaded successfully.');
              setState(() {
                movie = state.movie;
              });
            } else if (state.status == MovieDetailStatus.error) {
              print('❌ Error loading movie details: ${state.errorMessage}');
            }
          },
          builder: (context, state) {
            if (state.status == MovieDetailStatus.loading) {
              print('⏳ Loading movie details...');
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == MovieDetailStatus.error) {
              print('🚫 Displaying error screen.');
              return Center(
                  child: Text(state.errorMessage ?? 'Failed to load movie.'));
            }
            if (movie == null) {
              print('⚠️ No movie data yet.');
              return const SizedBox.shrink();
            }

            final userId = state.userId ?? '';
            print('👤 Current userId: $userId');

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  backgroundColor: Colors.black,
                  flexibleSpace: FlexibleSpaceBar(
                    title:
                        Text(movie!.name, style: const TextStyle(fontSize: 16)),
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
                          if (_isPlayerActive)
                            Builder(builder: (context) {
                              print('🎥 Building VideoPlayerWidget...');
                              return VideoPlayerWidget(
                                url: movie!.streamUrl ?? '',
                                posterUrl: movie!.streamIcon,
                                userId: userId,
                                contentId: movie!.id ?? '',
                                isLive:
                                    movie!.streamType.toLowerCase() == 'live',
                              );
                            })
                          else
                            InkWell(
                              onTap: () async {
                                print('▶️ Play button tapped! Activating player...');
                                // ✅ Delay to let Flutter surface fully initialize
                                await Future.delayed(
                                    const Duration(milliseconds: 350));
                                if (!mounted) {
                                  print('🧱 Widget unmounted before activation, skipping setState.');
                                  return;
                                }
                                setState(() {
                                  _isPlayerActive = true;
                                });
                              },
                              child:
                                  _buildPosterWithPlayButton(movie!.streamIcon),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie!.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        if (movie!.rating != null)
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text('${movie!.rating}'),
                            ],
                          ),
                        const SizedBox(height: 10),
                        Text('Category: ${movie!.categoryName ?? 'Unknown'}'),
                        const SizedBox(height: 10),
                        Text(
                            'Added: ${movie!.added?.toLocal().toString().split(' ')[0] ?? 'N/A'}'),
                        const SizedBox(height: 10),
                        Text(
                            'Last Updated: ${movie!.lastUpdated?.toLocal().toString().split(' ')[0] ?? 'N/A'}'),
                        const SizedBox(height: 10),
                        Text('Container: ${movie!.containerExtension ?? 'N/A'}'),
                        const SizedBox(height: 10),
                        Text('Stream Type: ${movie!.streamType}'),
                      ],
                    ),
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
