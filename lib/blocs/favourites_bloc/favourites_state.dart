// lib/blocs/favourites_bloc/favourites_state.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';

enum FavouritesStatus { initial, loading, loaded, error }

class FavouritesState extends Equatable {
  final FavouritesStatus status;
  final String? errorMessage;

  final List<Favourite> favouriteMovies;
  final List<Favourite> favouriteSeries;
  final List<Favourite> favouriteChannels;

  const FavouritesState({
    this.status = FavouritesStatus.initial,
    this.errorMessage,
    this.favouriteMovies = const [],
    this.favouriteSeries = const [],
    this.favouriteChannels = const [],
  });

  List<Favourite> get allFavourites => [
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
    List<Favourite>? favouriteMovies,
    List<Favourite>? favouriteSeries,
    List<Favourite>? favouriteChannels,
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
