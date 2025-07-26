import 'package:flutter_bloc/flutter_bloc.dart';
import 'movie_detail_event.dart';
import 'movie_detail_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/movie_model.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final ContentService _contentService;

  MovieDetailBloc({required ContentService contentService})
      : _contentService = contentService,
        super(const MovieDetailState()) {
    on<LoadMovieDetail>(_onLoadMovieDetail);
    on<SetUserId>(_onSetUserId); // ✅ new
  }

  // ✅ Save the userId in state
  void _onSetUserId(SetUserId event, Emitter<MovieDetailState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  Future<void> _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    try {
      final Movie movie = await _contentService.fetchMovieById(event.movieId);

      emit(state.copyWith(
        status: MovieDetailStatus.loaded,
        movie: movie,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MovieDetailStatus.error,
        errorMessage: 'Failed to load movie details. Please try again.',
      ));
    }
  }
}
