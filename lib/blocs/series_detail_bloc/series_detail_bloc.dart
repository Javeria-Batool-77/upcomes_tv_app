import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_event.dart';
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';

class SeriesDetailBloc extends Bloc<SeriesDetailEvent, SeriesDetailState> {
  final ContentService _contentService;

  SeriesDetailBloc({required ContentService contentService})
      : _contentService = contentService,
        super(const SeriesDetailState()) {
    on<LoadSeriesDetail>(_onLoadSeriesDetail);
    on<SelectSeason>(_onSelectSeason);
    on<SetUserId>(_onSetUserId); // ✅ new
  }

  // ✅ Save the userId in state
  void _onSetUserId(SetUserId event, Emitter<SeriesDetailState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  // ✅ Load the series detail by ID
  Future<void> _onLoadSeriesDetail(
    LoadSeriesDetail event,
    Emitter<SeriesDetailState> emit,
  ) async {
    emit(state.copyWith(status: SeriesDetailStatus.loading));
    try {
      final Series series = await _contentService.fetchSeriesById(event.seriesId);

      emit(state.copyWith(
        status: SeriesDetailStatus.loaded,
        series: series,
        selectedSeason:
            series.seasons.isNotEmpty ? series.seasons.first : null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SeriesDetailStatus.error,
        errorMessage: 'Failed to load series details. Please try again.',
      ));
    }
  }

  // ✅ Change selected season
  void _onSelectSeason(
    SelectSeason event,
    Emitter<SeriesDetailState> emit,
  ) {
    if (state.series != null && state.series!.seasons.isNotEmpty) {
      final selectedSeason = state.series!.seasons.firstWhere(
        (season) => season.seasonNumber == event.seasonNumber,
        orElse: () => state.series!.seasons.first,
      );
      emit(state.copyWith(selectedSeason: selectedSeason));
    }
  }
}
