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

  const MovieDetailScreen({
    Key? key,
    required this.id,
    required this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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

  Color get primary => Theme.of(context).primaryColor;
  Color get secondary => Colors.amber; // ⭐ Rating color

  // Poster (no back button here anymore — kept simple)
  Widget _buildPosterWithPlay(BuildContext context, String? poster) {
    return Stack(
      fit: StackFit.expand,
      children: [
        (poster != null && poster.isNotEmpty)
            ? Image.network(poster, fit: BoxFit.cover)
            : Image.asset('assets/images/adaptive_logo_icon.png', fit: BoxFit.cover),
        Center(
          child: Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white.withOpacity(0.95),
            size: 82,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(0.55), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primary.withOpacity(0.95)),
          const SizedBox(width: 12),
          Text(title, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 15)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<MovieDetailBloc, MovieDetailState>(
          listener: (context, state) {
            if (state.status == MovieDetailStatus.loaded) {
              setState(() => movie = state.movie);
            } else if (state.status == MovieDetailStatus.error) {
              // Optional: you already handle errors elsewhere; keeping consistent
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Failed to load movie.')),
              );
            }
          },
          builder: (context, state) {
            if (state.status == MovieDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (movie == null) return const SizedBox.shrink();

            final userId = state.userId ?? '';
            final isFavorite = state.isFavorite;
            final movieDetailBloc = context.read<MovieDetailBloc>();

            return SingleChildScrollView(
              child: Column(
                children: [
                  /// Poster / Player wrapped in a stack so back button always overlays
                  SizedBox(
                    height: 260,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Either the active player OR poster
                        if (_isPlayerActive)
                          VideoPlayerWidget(
                            url: movie!.streamUrl ?? '',
                            posterUrl: movie!.streamIcon,
                            userId: userId,
                            contentId: movie!.id ?? '',
                            isLive: movie!.streamType.toLowerCase() == 'live',
                          )
                        else
                          _buildPosterWithPlay(context, movie!.streamIcon),

                        // Back Button (always visible on top-left)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: SafeArea(
                            top: false,
                            bottom: false,
                            child: CircleAvatar(
                              backgroundColor: Colors.black.withOpacity(0.45),
                              radius: 20,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.arrow_back, color: Colors.white),
                                onPressed: () {
                                  // If player active, you may want to stop it first, but keep behavior unchanged:
                                  Navigator.pop(context);
                                },
                                tooltip: 'Back',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// Title + Rating + Favorite
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                movie!.name,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white.withOpacity(0.95),
                                    ),
                              ),
                            ),
                            if (movie!.rating != null && movie!.rating! > 0)
                              Row(
                                children: [
                                  Icon(Icons.star_rate_rounded, color: secondary, size: 22),
                                  Text(
                                    movie!.rating!.toStringAsFixed(1),
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: secondary,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => movieDetailBloc.add(const ToggleFavorite()),
                              child: Icon(
                                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                size: 28,
                                color: isFavorite ? primary : Colors.white70,
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 24),

                        /// Details Card (more visible)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.13),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: primary.withOpacity(0.25), width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Details",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.white.withOpacity(0.95))),
                              const SizedBox(height: 12),

                              detailRow("Category", movie!.categoryName ?? "N/A",
                                  Icons.category_outlined),
                              detailRow(
                                  "File Type",
                                  movie!.containerExtension?.toUpperCase() ?? "N/A",
                                  Icons.insert_drive_file_outlined),
                              detailRow(
                                  "Added",
                                  movie!.added?.toLocal().toString().split(' ')[0] ?? "N/A",
                                  Icons.calendar_month_outlined),
                              detailRow(
                                  "Last Updated",
                                  movie!.lastUpdated?.toLocal().toString().split(' ')[0] ?? "N/A",
                                  Icons.update_outlined),
                              detailRow(
                                  "Audience",
                                  movie!.isAdult ? "18+ Adult Only" : "General Audience",
                                  movie!.isAdult ? Icons.block : Icons.family_restroom_outlined),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
