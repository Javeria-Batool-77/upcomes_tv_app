// lib/blocs/series_detail_bloc/series_detail_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async'; // ✅ Import for StreamSubscription
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_event.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';
// ✅ New Favourites Imports
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart' as fav_event;

class SeriesDetailBloc extends Bloc<SeriesDetailEvent, SeriesDetailState> {
  final ContentService _contentService;
  final FavouritesBloc _favouritesBloc; // ✅ Favourites Bloc instance
  late final StreamSubscription _favouritesSubscription; // ✅ Subscription

  SeriesDetailBloc({
    required ContentService contentService,
    required FavouritesBloc favouritesBloc, // ✅ New required param
  })  : _contentService = contentService,
        _favouritesBloc = favouritesBloc, // ✅ Assign Favourites Bloc
        super(const SeriesDetailState()) {
    on<LoadSeriesDetail>(_onLoadSeriesDetail);
    on<SelectSeason>(_onSelectSeason);
    on<SetUserId>(_onSetUserId);
    on<ToggleFavorite>(_onToggleFavorite); // ✅ New Toggle Handler
    // 4. ✅ New internal event to handle status updates (defined below)
    on<_FavouriteStatusUpdated>(_onFavouriteStatusUpdated);

    // 5. ✅ Listen to FavouritesBloc state changes
    _favouritesSubscription = _favouritesBloc.stream.listen((favState) {
      // Only run the logic if we have a series loaded in the detail screen
      if (state.series != null) {
        final String contentId = state.series!.id ?? '';
        if (contentId.isEmpty) return;

        // Check if the content is now in the global list
        final bool isCurrentlyFavorite =
            _favouritesBloc.isContentFavorite(contentId);

        // Dispatch an internal event to update the SeriesDetailState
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
  void _onSetUserId(SetUserId event, Emitter<SeriesDetailState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  // 7. ✅ New handler to update local isFavorite state
  void _onFavouriteStatusUpdated(
      _FavouriteStatusUpdated event, Emitter<SeriesDetailState> emit) {
    // Only update if the status is actually different to avoid unnecessary rebuilds
    if (state.isFavorite != event.isFavorite) {
      print(
          '🔄 FavouritesBloc reported status change for series. Updating local isFavorite to ${event.isFavorite}.');
      emit(state.copyWith(isFavorite: event.isFavorite));
    }
  }

  // ✅ Load the series detail by ID (Updated to check fav status)
  Future<void> _onLoadSeriesDetail(
    LoadSeriesDetail event,
    Emitter<SeriesDetailState> emit,
  ) async {
    emit(state.copyWith(status: SeriesDetailStatus.loading));
    try {
      final Series series = await _contentService.fetchSeriesById(event.seriesId);

      // ✅ Check initial favorite status
      final String seriesIdString = series.id ?? '';
      final bool isFav = _favouritesBloc.isContentFavorite(seriesIdString);

      emit(state.copyWith(
        status: SeriesDetailStatus.loaded,
        series: series,
        selectedSeason:
            series.seasons.isNotEmpty ? series.seasons.first : null,
        isFavorite: isFav, // ✅ Set the initial favorite status
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SeriesDetailStatus.error,
        errorMessage: 'Failed to load series details. Please try again.',
      ));
    }
  }

  // ✅ Change selected season (existing code)
  void _onSelectSeason(
    SelectSeason event,
    Emitter<SeriesDetailState> emit,
  ) {
    if (state.series != null && state.series!.seasons.isNotEmpty) {
      final selectedSeason = state.series!.seasons.firstWhere(
        (season) => season.seasonNumber == event.seasonNumber,
        orElse: () => state.series!.seasons.first,
      );
      emit(state.copyWith(selectedSeason: selectedSeason));
    }
  }

  /// ✅ Handles the toggle button press
  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<SeriesDetailState> emit,
  ) async {
    final series = state.series;
    final userId = state.userId;

    if (series == null || userId == null) {
      return;
    }

    // 💡 Use null-coalescing operator (??) to ensure contentId is a non-nullable String.
    final String contentId = series.id ?? '';

    // Safety check: if the ID is missing, we must abort the action.
    if (contentId.isEmpty) {
      print('⚠️ Toggle failed: Series ID is null or empty. Cannot add/remove favorite.');
      return;
    }

    // 1. Dispatch the toggle event to the FavouritesBloc
    _favouritesBloc.add(
      fav_event.ToggleFavouriteEvent(
        contentId: contentId,
        contentType: 'series', // ✅ Correct type
        name: series.name,
        // Use 'cover' property for image in the FavouritesBloc event for series
        image: series.cover ?? '',
      ),
    );

    // 2. Optimistically update the local state immediately for a responsive UI
    emit(state.copyWith(
      isFavorite: !state.isFavorite,
    ));
  }
}

// 8. ✅ Internal event class defined here at the bottom of the BLoC file, just like in movie_detail_bloc.dart
class _FavouriteStatusUpdated extends SeriesDetailEvent {
  final bool isFavorite;
  const _FavouriteStatusUpdated(this.isFavorite);

  @override
  List<Object?> get props => [isFavorite];
}
