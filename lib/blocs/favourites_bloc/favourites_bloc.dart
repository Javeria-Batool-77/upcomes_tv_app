// lib/blocs/favourites_bloc/favourites_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/services/favourites_service.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart'; 
import 'package:collection/collection.dart';

class FavouritesBloc extends Bloc<FavouritesEvent, FavouritesState> {
  // Service instance is private
  final FavoriteService _favouritesService; 
  String? _userId;

  FavouritesBloc({required FavoriteService favouritesService})
      : _favouritesService = favouritesService,
        super(const FavouritesState()) {
    on<SetUserId>(_onSetUserId);
    on<LoadFavourites>(_onLoadFavourites);
    on<ToggleFavouriteEvent>(_onToggleFavourite);
  }

  /// ✅ store userId after login
  void _onSetUserId(SetUserId event, Emitter<FavouritesState> emit) {
    _userId = event.userId;
  }

  /// ✅ load all favourites for user
  Future<void> _onLoadFavourites(
      LoadFavourites event, Emitter<FavouritesState> emit) async {
    emit(state.copyWith(status: FavouritesStatus.loading));

    final userId = event.userId ?? _userId;
    if (userId == null) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'User ID not set in FavouritesBloc.',
      ));
      return;
    }

    try {
      // 🐛 CORRECTION: Use the correct service instance and method name
      final favData =
          await _favouritesService.getFavoriteContent(userId); 

      // 💡 CORRECTION: Use the FavoriteContentProjection model for lists
      final List<FavoriteContentProjection> movies = [];
      final List<FavoriteContentProjection> series = [];
      final List<FavoriteContentProjection> channels = [];

      // Parse content list (already using the lightweight projection)
      for (var contentItem in favData.content) {
        switch (contentItem.streamType) {
          case 'movie':
            movies.add(contentItem);
            break;
          case 'series':
            series.add(contentItem);
            break;
          case 'live':
            channels.add(contentItem);
            break;
        }
      }

      emit(state.copyWith(
        status: FavouritesStatus.loaded,
        favouriteMovies: movies,
        favouriteSeries: series,
        favouriteChannels: channels,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'Failed to load favourites. Please try again.', 
      ));
    }
  }

  /// ✅ toggle favourite (add/remove)
  Future<void> _onToggleFavourite(
      ToggleFavouriteEvent event, Emitter<FavouritesState> emit) async {
    final userId = _userId;
    if (userId == null) {
      return; 
    }

    final contentId = event.contentId;
    final allFavourites = state.allFavourites; 
    
    // 💡 FIX 1: Find the item locally using its contentId
    // contentId is the unique ID of the media item (Movie/Series/Channel)
    final existing = allFavourites.firstWhereOrNull((f) => 
        f.contentId == contentId
    ); 

    try {
      final response = await _favouritesService.toggleFavoriteStatus(
        userId: userId,
        contentId: contentId,
        contentType: event.contentType,
      );

      if (response['status'] == 'removed' && existing != null) {
        // Remove the existing projection from local state
        emit(_removeFromLocal(existing));
      } else if (response['status'] == 'added') {
        
        // 💡 FIX 2: Create a new projection item using data from the event and the API response
        final newFav = FavoriteContentProjection(
          contentId: contentId, // Content ID from the event
          favoriteId: response['favorite_id'] as String, // ID of the Favorite record from API
          name: event.name,
          // Use the correct image property based on content type
          streamIcon: event.contentType != 'series' ? event.image : null,
          cover: event.contentType == 'series' ? event.image : null,
          streamType: event.contentType,
          addedAt: DateTime.now(),
        );
        emit(_addToLocal(newFav));
      }
    } catch (e) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'Failed to toggle favourite.',
      ));
    }
  }

  // ✅ NEW METHOD: To be called by detail BLoCs (like MovieDetailBloc)
  bool isContentFavorite(String contentId) {
    // Uses the existing allFavourites getter from FavouritesState
    return state.allFavourites.any((f) => f.contentId == contentId);
  }

  // 🐛 CORRECTION: Update helper methods to use FavoriteContentProjection
  FavouritesState _addToLocal(FavoriteContentProjection fav) {
    final movies = List<FavoriteContentProjection>.from(state.favouriteMovies);
    final series = List<FavoriteContentProjection>.from(state.favouriteSeries);
    final channels = List<FavoriteContentProjection>.from(state.favouriteChannels);

    switch (fav.streamType) {
      case 'movie':
        movies.add(fav);
        break;
      case 'series':
        series.add(fav);
        break;
      case 'live':
        channels.add(fav);
        break;
    }

    return state.copyWith(
      favouriteMovies: movies,
      favouriteSeries: series,
      favouriteChannels: channels,
    );
  }

  // 🐛 CORRECTION: Update helper methods to use FavoriteContentProjection
  FavouritesState _removeFromLocal(FavoriteContentProjection fav) {
    final movies = List<FavoriteContentProjection>.from(state.favouriteMovies);
    final series = List<FavoriteContentProjection>.from(state.favouriteSeries);
    final channels = List<FavoriteContentProjection>.from(state.favouriteChannels);

    switch (fav.streamType) {
      case 'movie':
        // 💡 FIX 3: Removal logic correctly uses contentId
        movies.removeWhere((f) => f.contentId == fav.contentId); 
        break;
      case 'series':
        series.removeWhere((f) => f.contentId == fav.contentId);
        break;
      case 'live':
        channels.removeWhere((f) => f.contentId == fav.contentId);
        break;
    }

    return state.copyWith(
      favouriteMovies: movies,
      favouriteSeries: series,
      favouriteChannels: channels,
    );
  }
}