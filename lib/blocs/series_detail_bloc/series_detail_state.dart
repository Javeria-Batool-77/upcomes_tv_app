import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';

enum SeriesDetailStatus { initial, loading, loaded, error }

class SeriesDetailState extends Equatable {
  final SeriesDetailStatus status;
  final Series? series;
  final Season? selectedSeason;
  final String? errorMessage;
  final String? userId; // ✅ added for tracking

  const SeriesDetailState({
    this.status = SeriesDetailStatus.initial,
    this.series,
    this.selectedSeason,
    this.errorMessage,
    this.userId,
  });

  SeriesDetailState copyWith({
    SeriesDetailStatus? status,
    Series? series,
    Season? selectedSeason,
    String? errorMessage,
    String? userId,
  }) {
    return SeriesDetailState(
      status: status ?? this.status,
      series: series ?? this.series,
      selectedSeason: selectedSeason ?? this.selectedSeason,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [status, series, selectedSeason, errorMessage, userId];
}
