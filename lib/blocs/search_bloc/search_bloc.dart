// lib/blocs/search_bloc/search_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_event.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_state.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/services/search_service.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  String _currentUserId = '';
  List<BasicContent> _allSearchResults = [];

  SearchBloc() : super(const SearchState()) {
    on<SetUserId>(_onSetUserId);
    on<SearchQueryChanged>(_onSearchQueryChanged,
        transformer: debounce(const Duration(milliseconds: 400)));
    on<FilterSelected>(_onFilterSelected);
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<ClearAllRecentSearches>(_onClearAllRecentSearches);
    on<DeleteSearchHistoryItem>(_onDeleteSearchHistoryItem);
  }

  // ✅ Debouncer for smooth typing
  EventTransformer<T> debounce<T>(Duration duration) {
    return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
  }

  // ✅ Set user ID
  void _onSetUserId(SetUserId event, Emitter<SearchState> emit) {
    _currentUserId = event.userId;
    print('✅ [SearchBloc] User ID set: $_currentUserId');
  }

  // ✅ Perform backend search
  Future<void> _onSearchQueryChanged(
      SearchQueryChanged event, Emitter<SearchState> emit) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      final history =
          await SearchService.getSearchHistory(userId: _currentUserId);
      return emit(state.copyWith(
        status: SearchStatus.initial,
        query: '',
        searchResults: [],
        recentSearches: history,
      ));
    }

    emit(state.copyWith(status: SearchStatus.searching, query: query));

    try {
      final results = await SearchService.searchContent(
        query: query,
        userId: _currentUserId,
      );

      // ✅ Directly assign results (no favourites logic now)
      _allSearchResults = results;

      final filtered = _applyFilter(_allSearchResults, state.selectedFilter);

      emit(state.copyWith(
        status: SearchStatus.loaded,
        searchResults: filtered,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // ✅ Filter tab switch
  void _onFilterSelected(FilterSelected event, Emitter<SearchState> emit) {
    final filtered = _applyFilter(_allSearchResults, event.filter);
    emit(state.copyWith(
      selectedFilter: event.filter,
      searchResults: filtered,
    ));
  }

  // ✅ Load search history
  Future<void> _onLoadRecentSearches(
      LoadRecentSearches event, Emitter<SearchState> emit) async {
    final history =
        await SearchService.getSearchHistory(userId: _currentUserId);
    emit(state.copyWith(recentSearches: history));
  }

  // ✅ Clear all history
  Future<void> _onClearAllRecentSearches(
      ClearAllRecentSearches event, Emitter<SearchState> emit) async {
    await SearchService.clearAllSearchHistory(userId: _currentUserId);
    emit(state.copyWith(recentSearches: []));
  }

  // ✅ Delete single history item (with debug logs)
  Future<void> _onDeleteSearchHistoryItem(
    DeleteSearchHistoryItem event,
    Emitter<SearchState> emit,
  ) async {
    print('🧩 [SearchBloc] DeleteSearchHistoryItem event received');
    print('   → historyId: ${event.historyId}');
    print('   → currentUserId: $_currentUserId');

    try {
      final deleteResponse = await SearchService.deleteSearchHistoryItem(
        historyId: event.historyId,
        userId: _currentUserId,
      );
      print('🧩 [SearchBloc] deleteSearchHistoryItem response: $deleteResponse');

      print('🧩 [SearchBloc] Fetching updated search history...');
      final history =
          await SearchService.getSearchHistory(userId: _currentUserId);
      print('🧩 [SearchBloc] Updated history count: ${history.length}');

      emit(state.copyWith(recentSearches: history));
      print('✅ [SearchBloc] State updated after deletion.');
    } catch (e, st) {
      print('❌ [SearchBloc] Error deleting history item: $e');
      print(st);
    }
  }

  // ✅ Local filtering
  List<BasicContent> _applyFilter(
      List<BasicContent> all, ContentFilter filter) {
    switch (filter) {
      case ContentFilter.movies:
        return all.where((c) => c.type == 'movie').toList();
      case ContentFilter.series:
        return all.where((c) => c.type == 'series').toList();
      case ContentFilter.liveChannels:
        return all.where((c) => c.type == 'live_channel').toList();
      case ContentFilter.all:
        return all;
    }
  }
}
