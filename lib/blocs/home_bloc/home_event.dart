// lib/blocs/home_bloc/home_event.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomePage extends HomeEvent {}

class ToggleFavoriteEvent extends HomeEvent {
  final BasicContent content;
  const ToggleFavoriteEvent(this.content);

  @override
  List<Object?> get props => [content];
}

class RemoveContinueWatchingEvent extends HomeEvent {
  final BasicContent content;
  const RemoveContinueWatchingEvent(this.content);

  @override
  List<Object?> get props => [content];
}

class LoadMoreHorizontalContentEvent extends HomeEvent {
  final String section;
  const LoadMoreHorizontalContentEvent(this.section);

  @override
  List<Object?> get props => [section];
}

class LoadMoreVerticalContentEvent extends HomeEvent {
  final String contentType;
  final int page;

  const LoadMoreVerticalContentEvent({
    required this.contentType,
    required this.page,
  });

  @override
  List<Object?> get props => [contentType, page];
}

class UpdateFavoritesFromHome extends HomeEvent {
  // ✅ CORRECTION: Changed type from List<BasicContent> to FavouritesState
  final FavouritesState favourites;
  const UpdateFavoritesFromHome(this.favourites);

  @override
  List<Object?> get props => [favourites];
}

class SetUserId extends HomeEvent {
  final String userId;
  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UpdateContentFilter extends HomeEvent {
  final ContentFilter filter;
  const UpdateContentFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}