// lib/blocs/favourites_bloc/favourites_event.dart
import 'package:equatable/equatable.dart';

abstract class FavouritesEvent extends Equatable {
  const FavouritesEvent();

  @override
  List<Object?> get props => [];
}

/// ✅ Set the logged-in user's ID
class SetUserId extends FavouritesEvent {
  final String userId;
  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// ✅ Load user's favourites
class LoadFavourites extends FavouritesEvent {
  final String? userId;
  const LoadFavourites({this.userId});

  @override
  List<Object?> get props => [userId];
}

/// ✅ Toggle favourite (add or remove)
class ToggleFavouriteEvent extends FavouritesEvent {
  final String contentId;
  final String contentType;
  final String name;
  final String image;

  const ToggleFavouriteEvent({
    required this.contentId,
    required this.contentType,
    required this.name,
    required this.image,
  });

  @override
  List<Object?> get props => [contentId, contentType];
}
