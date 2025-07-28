// lib/blocs/search_bloc/search_event.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SetUserId extends SearchEvent {
  final String userId;
  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterSelected extends SearchEvent {
  final ContentFilter filter;
  const FilterSelected(this.filter);

  @override
  List<Object?> get props => [filter];
}

class LoadRecentSearches extends SearchEvent {
  const LoadRecentSearches();
}

class ClearAllRecentSearches extends SearchEvent {
  const ClearAllRecentSearches();
}

class DeleteSearchHistoryItem extends SearchEvent {
  final String historyId;
  const DeleteSearchHistoryItem(this.historyId);

  @override
  List<Object?> get props => [historyId];
}

class ToggleFavoriteEvent extends SearchEvent {
  final BasicContent content;
  const ToggleFavoriteEvent(this.content);

  @override
  List<Object?> get props => [content];
}
