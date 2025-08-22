// lib/blocs/movie_detail_bloc/movie_detail_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async'; // 1. ✅ Import for StreamSubscription
import 'movie_detail_event.dart';
import 'movie_detail_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/movie_model.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart' as fav_event;

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final ContentService _contentService;
  final FavouritesBloc _favouritesBloc;
  // 3. ✅ Declare a subscription to FavouritesBloc state changes
  late final StreamSubscription _favouritesSubscription;

  MovieDetailBloc({
    required ContentService contentService,
    required FavouritesBloc favouritesBloc,
  })  : _contentService = contentService,
        _favouritesBloc = favouritesBloc,
        super(const MovieDetailState()) {
    on<LoadMovieDetail>(_onLoadMovieDetail);
    on<SetUserId>(_onSetUserId);
    on<ToggleFavorite>(_onToggleFavorite);
    // 4. ✅ New internal event to handle status updates
    on<_FavouriteStatusUpdated>(_onFavouriteStatusUpdated);

    // 5. ✅ Listen to FavouritesBloc state changes
    _favouritesSubscription = _favouritesBloc.stream.listen((favState) {
      // Only run the logic if we have a movie loaded in the detail screen
      if (state.movie != null) {
        // We use the ID, and assert that it must be a String here.
        // If it's nullable (String?), .toString() is not enough.
        // We ensure it is non-nullable by providing a default if needed.
        final String contentId = state.movie!.id ?? ''; // Safety check in listener

        // Check if the content is now in the global list
        final bool isCurrentlyFavorite =
            _favouritesBloc.isContentFavorite(contentId);

        // Dispatch an internal event to update the MovieDetailState
        add(_FavouriteStatusUpdated(isCurrentlyFavorite));
      }
    });
  }

  // 6. ✅ Dispose of the subscription when the BLoC is closed
  @override
  Future<void> close() {
    _favouritesSubscription.cancel();
    return super.close();
  }

  /// ✅ Save the userId in state
  void _onSetUserId(SetUserId event, Emitter<MovieDetailState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  // 7. ✅ New handler to update local isFavorite state
  void _onFavouriteStatusUpdated(
      _FavouriteStatusUpdated event, Emitter<MovieDetailState> emit) {
    // Only update if the status is actually different to avoid unnecessary rebuilds
    if (state.isFavorite != event.isFavorite) {
      print(
          '🔄 FavouritesBloc reported status change. Updating local isFavorite to ${event.isFavorite}.');
      emit(state.copyWith(isFavorite: event.isFavorite));
    }
  }

  Future<void> _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    try {
      final Movie movie = await _contentService.fetchMovieById(event.movieId);

      // NOTE: The movie detail API probably returns the MongoDB string ID now
      // We will trust the Movie model's `id` field.
      final String movieIdString =
          movie.id ?? ''; // 💡 FIX: Safely assign to String, default to empty string

      // ✅ Check favorite status using the new method (assumed to be added to FavouritesBloc)
      final bool isFav = _favouritesBloc.isContentFavorite(movieIdString);

      emit(state.copyWith(
        status: MovieDetailStatus.loaded,
        movie: movie,
        isFavorite: isFav, // ✅ Set the initial favorite status
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MovieDetailStatus.error,
        errorMessage: 'Failed to load movie details. Please try again.',
      ));
    }
  }

  /// ✅ Handles the toggle button press
  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<MovieDetailState> emit,
  ) async {
    final movie = state.movie;
    final userId = state.userId;

    if (movie == null || userId == null) {
      return;
    }

    // 💡 FIX: Use the null-coalescing operator (??) to ensure contentId is a non-nullable String.
    final String contentId = movie.id ?? '';

    // Safety check: if the ID is missing, we must abort the action.
    if (contentId.isEmpty) {
      print('⚠️ Toggle failed: Movie ID is null or empty. Cannot add/remove favorite.');
      return;
    }

    // 1. Dispatch the toggle event to the FavouritesBloc
    _favouritesBloc.add(
      fav_event.ToggleFavouriteEvent(
        contentId: contentId, // ✅ This is now guaranteed non-nullable
        contentType: 'movie',
        name: movie.name,
        image: movie.streamIcon ?? '',
      ),
    );

    // 2. Optimistically update the local state immediately for a responsive UI
    emit(state.copyWith(
      isFavorite: !state.isFavorite,
    ));
  }
}

// 8. ✅ New internal event class (underscore makes it private)
class _FavouriteStatusUpdated extends MovieDetailEvent {
  final bool isFavorite;
  const _FavouriteStatusUpdated(this.isFavorite);

  @override
  List<Object?> get props => [isFavorite];
}
