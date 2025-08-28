// lib/blocs/home_bloc/home_bloc.dart
// ignore_for_file: unnecessary_cast

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_event.dart' as home_events;
import 'package:upcomes_tv_app/blocs/home_bloc/home_state.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/services/continue_watching_service.dart';

class HomeBloc extends Bloc<home_events.HomeEvent, HomeState> {
  final ContentService _contentService;

  String _currentUserId = '';

  HomeBloc({
    required ContentService contentService,
    required ContinueWatchingService continueWatchingService,
  })  : _contentService = contentService,
        super(const HomeState()) {
    on<home_events.SetUserId>(_onSetUserId);
    on<home_events.LoadHomePage>(_onLoadHomePage);
    on<home_events.RemoveContinueWatchingEvent>(_onRemoveContinueWatching);
    on<home_events.UpdateContentFilter>(_onUpdateContentFilter);
    on<home_events.LoadMoreVerticalContentEvent>(_onLoadMoreVerticalContent);
  }

  // ✅ Set User ID
  void _onSetUserId(home_events.SetUserId event, Emitter<HomeState> emit) {
    _currentUserId = event.userId;
    print('✅ [HomeBloc] User ID set: $_currentUserId');
  }

  // ✅ Load Home Page with all content including Continue Watching
  Future<void> _onLoadHomePage(
    home_events.LoadHomePage event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status == HomeStatus.loading) return;

    emit(state.copyWith(status: HomeStatus.loading));

    try {
      print('📡 Fetching all home screen data...');

      // Run all in parallel except continueWatching (it needs userId)
      final futures = await Future.wait([
        _contentService.fetchFeaturedBanner(),
        _contentService.fetchMovies(),
        _contentService.fetchSeries(),
        _contentService.fetchLiveChannels(),
        _contentService.fetchRecommendations(),
      ]);

      final featuredBanners = futures[0] as List<BasicContent>;
      final movies = futures[1] as List<BasicContent>;
      final series = futures[2] as List<BasicContent>;
      final liveChannels = futures[3] as List<BasicContent>;
      final recommendations = futures[4] as List<BasicContent>;

      // 🟢 Continue Watching (if user logged in)
      List<BasicContent> continueWatching = [];
      if (_currentUserId.isNotEmpty) {
        try {
          final cwItems =
              await ContinueWatchingService.getUserContinueWatching(_currentUserId);
          continueWatching = cwItems.map((item) {
            return BasicContent(
              id: item.contentId,
              name: item.content.name,
              image: item.content.image,
              type: item.content.type,
            );
          }).toList();
        } catch (e) {
          print("⚠️ Failed to fetch Continue Watching: $e");
        }
      }

      emit(state.copyWith(
        status: HomeStatus.loaded,
        featuredBanners: featuredBanners,
        movies: movies,
        series: series,
        liveChannels: liveChannels,
        topPicks: recommendations,
        continueWatching: continueWatching,
      ));

      print('✅ [HomeBloc] Home content loaded successfully.');
    } catch (e, st) {
      print('❌ [HomeBloc] Failed to load home screen: $e');
      print(st);
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // ✅ Remove item from Continue Watching (UI + backend)
  void _onRemoveContinueWatching(
      home_events.RemoveContinueWatchingEvent event,
      Emitter<HomeState> emit) async {
    try {
      final success =
          await ContinueWatchingService.removeItem(_currentUserId, event.content.id);

      if (success) {
        final updatedList = List<BasicContent>.from(state.continueWatching)
          ..removeWhere((c) => c.id == event.content.id);
        emit(state.copyWith(continueWatching: updatedList));
        print("✅ Removed from Continue Watching");
      } else {
        print("⚠️ Backend failed to remove Continue Watching item.");
      }
    } catch (e) {
      print("⚠️ Failed to remove from Continue Watching: $e");
    }
  }

  Future<void> _onLoadMoreVerticalContent(
    home_events.LoadMoreVerticalContentEvent event,
    Emitter<HomeState> emit,
  ) async {
    try {
      print('📡 Loading more ${event.contentType}...');

      List<BasicContent> newItems = [];

      if (event.contentType == 'Movies') {
        newItems = await _contentService.fetchMovies();
        final updatedList = [
          ...state.movies,
          ...newItems.where((n) => !state.movies.any((m) => m.id == n.id)),
        ];
        emit(state.copyWith(movies: updatedList));
      } else if (event.contentType == 'Series') {
        newItems = await _contentService.fetchSeries();
        final updatedList = [
          ...state.series,
          ...newItems.where((n) => !state.series.any((m) => m.id == n.id)),
        ];
        emit(state.copyWith(series: updatedList));
      } else if (event.contentType == 'Live Channels') {
        newItems = await _contentService.fetchLiveChannels();
        final updatedList = [
          ...state.liveChannels,
          ...newItems
              .where((n) => !state.liveChannels.any((m) => m.id == n.id)),
        ];
        emit(state.copyWith(liveChannels: updatedList));
      }

      print('✅ Added ${newItems.length} new ${event.contentType}.');
    } catch (e) {
      print('❌ Failed to load more ${event.contentType}: $e');
    }
  }

  // ✅ Filter handler
  void _onUpdateContentFilter(
      home_events.UpdateContentFilter event, Emitter<HomeState> emit) {
    emit(state.copyWith(selectedFilter: event.filter));
  }
}
