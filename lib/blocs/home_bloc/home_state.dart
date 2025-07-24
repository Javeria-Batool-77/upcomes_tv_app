// lib/blocs/home_bloc/home_state.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.featuredBanners = const [],
    this.continueWatching = const [],
    this.topPicks = const [],
    this.movies = const [],
    this.series = const [],
    this.liveChannels = const [],
    this.isLoadingMoreVerticalContent = false,
    this.selectedFilter = ContentFilter.all,
    this.errorMessage,
  });

  final HomeStatus status;
  final List<BasicContent> featuredBanners;
  final List<BasicContent> continueWatching;
  final List<BasicContent> topPicks;
  final List<BasicContent> movies;
  final List<BasicContent> series;
  final List<BasicContent> liveChannels;
  final bool isLoadingMoreVerticalContent;
   final ContentFilter selectedFilter;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    List<BasicContent>? featuredBanners,
    List<BasicContent>? continueWatching,
    List<BasicContent>? topPicks,
    List<BasicContent>? movies,
    List<BasicContent>? series,
    List<BasicContent>? liveChannels,
    bool? isLoadingMoreVerticalContent,
     ContentFilter? selectedFilter,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      featuredBanners: featuredBanners ?? this.featuredBanners,
      continueWatching: continueWatching ?? this.continueWatching,
      topPicks: topPicks ?? this.topPicks,
      movies: movies ?? this.movies,
      series: series ?? this.series,
      liveChannels: liveChannels ?? this.liveChannels,
      isLoadingMoreVerticalContent: isLoadingMoreVerticalContent ?? this.isLoadingMoreVerticalContent,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    featuredBanners,
    continueWatching,
    topPicks,
    movies,
    series,
    liveChannels,
    isLoadingMoreVerticalContent,
    selectedFilter,
    errorMessage,
  ];
}