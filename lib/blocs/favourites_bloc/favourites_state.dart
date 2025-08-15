// lib/blocs/favourites_bloc/favourites_state.dart

import 'package:equatable/equatable.dart';
// 💡 CORRECTION: Import the specific projection model
import 'package:upcomes_tv_app/models/favourites_model.dart'; 

enum FavouritesStatus { initial, loading, loaded, error }

class FavouritesState extends Equatable {
  final FavouritesStatus status;
  final String? errorMessage;

  // 🐛 CORRECTION: Use FavoriteContentProjection
  final List<FavoriteContentProjection> favouriteMovies;
  final List<FavoriteContentProjection> favouriteSeries;
  final List<FavoriteContentProjection> favouriteChannels;

  const FavouritesState({
    this.status = FavouritesStatus.initial,
    this.errorMessage,
    this.favouriteMovies = const [],
    this.favouriteSeries = const [],
    this.favouriteChannels = const [],
  });

  // 🐛 CORRECTION: Use FavoriteContentProjection
  List<FavoriteContentProjection> get allFavourites => [
        ...favouriteMovies,
        ...favouriteSeries,
        ...favouriteChannels,
      ];

  @override
  List<Object?> get props => [
        status,
        errorMessage,
        favouriteMovies,
        favouriteSeries,
        favouriteChannels,
      ];

  FavouritesState copyWith({
    FavouritesStatus? status,
    String? errorMessage,
    // 🐛 CORRECTION: Use FavoriteContentProjection
    List<FavoriteContentProjection>? favouriteMovies,
    List<FavoriteContentProjection>? favouriteSeries,
    List<FavoriteContentProjection>? favouriteChannels,
  }) {
    return FavouritesState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      favouriteMovies: favouriteMovies ?? this.favouriteMovies,
      favouriteSeries: favouriteSeries ?? this.favouriteSeries,
      favouriteChannels: favouriteChannels ?? this.favouriteChannels,
    );
  }
}