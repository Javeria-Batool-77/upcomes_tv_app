import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/movie_model.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final Movie? movie;
  final String? errorMessage;
  final String? userId; // ✅ added

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.movie,
    this.errorMessage,
    this.userId,
  });

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    Movie? movie,
    String? errorMessage,
    String? userId,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      movie: movie ?? this.movie,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [status, movie, errorMessage, userId];
}
