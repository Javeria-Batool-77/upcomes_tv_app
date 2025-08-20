// lib/blocs/series_detail_bloc/series_detail_event.dart

import 'package:equatable/equatable.dart';

abstract class SeriesDetailEvent extends Equatable {
  const SeriesDetailEvent();

  @override
  List<Object?> get props => [];
}

// Load series details
class LoadSeriesDetail extends SeriesDetailEvent {
  final String seriesId;

  const LoadSeriesDetail(this.seriesId);

  @override
  List<Object?> get props => [seriesId];
}

// Select a specific season
class SelectSeason extends SeriesDetailEvent {
  final int seasonNumber;

  const SelectSeason(this.seasonNumber);

  @override
  List<Object?> get props => [seasonNumber];
}

// ✅ Store userId for progress tracking
class SetUserId extends SeriesDetailEvent {
  final String userId;

  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

// ✅ NEW: Event to toggle favorite status from UI
class ToggleFavorite extends SeriesDetailEvent {
  const ToggleFavorite();
}
