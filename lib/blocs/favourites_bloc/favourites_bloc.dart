// lib/blocs/favourites_bloc/favourites_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/services/favourites_service.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';
import 'package:collection/collection.dart';

class FavouritesBloc extends Bloc<FavouritesEvent, FavouritesState> {
  final FavouriteService _favouriteService;
  String? _userId; // ✅ Store userId inside the bloc

  FavouritesBloc({required FavouriteService favouriteService})
      : _favouriteService = favouriteService,
        super(const FavouritesState()) {
    on<SetUserId>(_onSetUserId);
    on<LoadFavourites>(_onLoadFavourites);
    on<ToggleFavouriteEvent>(_onToggleFavourite);
  }

  /// ✅ Set userId once (from login)
  void _onSetUserId(SetUserId event, Emitter<FavouritesState> emit) {
    _userId = event.userId;
  }

  /// ✅ Load all favourites for a given user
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
      final favourites = await _favouriteService.getFavourites(userId: userId);

      emit(state.copyWith(
        status: FavouritesStatus.loaded,
        favouriteMovies:
            favourites.where((fav) => fav.contentType == 'movie').toList(),
        favouriteSeries:
            favourites.where((fav) => fav.contentType == 'series').toList(),
        favouriteChannels:
            favourites.where((fav) => fav.contentType == 'channel').toList(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'Failed to load favourites. Please try again.',
      ));
    }
  }

  /// ✅ Toggle favourite (add/remove)
  Future<void> _onToggleFavourite(
      ToggleFavouriteEvent event, Emitter<FavouritesState> emit) async {
    final userId = _userId;
    if (userId == null) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'User ID not set in FavouritesBloc.',
      ));
      return;
    }

    final contentId = event.contentId;
    final contentType = event.contentType;

    // Check if already favourited
    final allFavourites = [
      ...state.favouriteMovies,
      ...state.favouriteSeries,
      ...state.favouriteChannels,
    ];
    final existing =
        allFavourites.firstWhereOrNull((f) => f.contentId == contentId);

    // --- CASE 1: REMOVE ---
    if (existing != null) {
      emit(_removeFromLocal(existing));
      try {
        await _favouriteService.removeFromFavourites(existing.id);
      } catch (e) {
        add(LoadFavourites());
      }
      return;
    }

    // --- CASE 2: ADD ---
    try {
      final response = await _favouriteService.addToFavourites(
        userId: userId,
        contentId: contentId,
        contentType: contentType,
      );

      final newFav = Favourite(
        id: response['id'] ?? '',
        userId: userId,
        contentId: contentId,
        name: event.name,
        image: event.image,
        contentType: contentType,
        isFavourite: true,
      );

      emit(_addToLocal(newFav));
    } catch (e) {
      emit(state.copyWith(
        status: FavouritesStatus.error,
        errorMessage: 'Failed to toggle favourite.',
      ));
    }
  }

  // ✅ Helper: Add to correct category list
  FavouritesState _addToLocal(Favourite fav) {
    final movies = List<Favourite>.from(state.favouriteMovies);
    final series = List<Favourite>.from(state.favouriteSeries);
    final channels = List<Favourite>.from(state.favouriteChannels);

    switch (fav.contentType) {
      case 'movie':
        movies.add(fav);
        break;
      case 'series':
        series.add(fav);
        break;
      case 'channel':
        channels.add(fav);
        break;
    }

    return state.copyWith(
      favouriteMovies: movies,
      favouriteSeries: series,
      favouriteChannels: channels,
    );
  }

  // ✅ Helper: Remove from correct category list
  FavouritesState _removeFromLocal(Favourite fav) {
    final movies = List<Favourite>.from(state.favouriteMovies);
    final series = List<Favourite>.from(state.favouriteSeries);
    final channels = List<Favourite>.from(state.favouriteChannels);

    switch (fav.contentType) {
      case 'movie':
        movies.removeWhere((f) => f.id == fav.id);
        break;
      case 'series':
        series.removeWhere((f) => f.id == fav.id);
        break;
      case 'channel':
        channels.removeWhere((f) => f.id == fav.id);
        break;
    }

    return state.copyWith(
      favouriteMovies: movies,
      favouriteSeries: series,
      favouriteChannels: channels,
    );
  }
}
