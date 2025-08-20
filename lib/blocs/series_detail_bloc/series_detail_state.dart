// lib/blocs/series_detail_bloc/series_detail_state.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';

enum SeriesDetailStatus { initial, loading, loaded, error }

class SeriesDetailState extends Equatable {
  final SeriesDetailStatus status;
  final Series? series;
  final Season? selectedSeason;
  final String? errorMessage;
  final String? userId;
  final bool isFavorite; // ✅ NEW: Track favorite status

  const SeriesDetailState({
    this.status = SeriesDetailStatus.initial,
    this.series,
    this.selectedSeason,
    this.errorMessage,
    this.userId,
    this.isFavorite = false, // ✅ Default to false
  });

  SeriesDetailState copyWith({
    SeriesDetailStatus? status,
    Series? series,
    Season? selectedSeason,
    String? errorMessage,
    String? userId,
    bool? isFavorite, // ✅ Allow updating isFavorite
  }) {
    return SeriesDetailState(
      status: status ?? this.status,
      series: series ?? this.series,
      selectedSeason: selectedSeason ?? this.selectedSeason,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
      isFavorite: isFavorite ?? this.isFavorite, // ✅
    );
  }

  @override
  List<Object?> get props =>
      [status, series, selectedSeason, errorMessage, userId, isFavorite];
}
