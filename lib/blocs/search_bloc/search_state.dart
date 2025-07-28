// lib/blocs/search_bloc/search_state.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';

enum SearchStatus { initial, searching, loaded, error }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.searchResults = const [],
    this.selectedFilter = ContentFilter.all,
    this.recentSearches = const [],
    this.errorMessage,
  });

  final SearchStatus status;
  final String query;
  final List<BasicContent> searchResults;
  final ContentFilter selectedFilter;
  final List<Map<String, dynamic>> recentSearches; // each = {id, query, created_at}
  final String? errorMessage;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<BasicContent>? searchResults,
    ContentFilter? selectedFilter,
    List<Map<String, dynamic>>? recentSearches,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      searchResults: searchResults ?? this.searchResults,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      recentSearches: recentSearches ?? this.recentSearches,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        searchResults,
        selectedFilter,
        recentSearches,
        errorMessage,
      ];
}
