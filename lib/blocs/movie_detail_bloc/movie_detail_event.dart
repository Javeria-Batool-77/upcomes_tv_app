import 'package:equatable/equatable.dart';

abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();

  @override
  List<Object?> get props => [];
}

// Load movie detail
class LoadMovieDetail extends MovieDetailEvent {
  final String movieId;

  const LoadMovieDetail(this.movieId);

  @override
  List<Object?> get props => [movieId];
}

// Save movie progress for Continue Watching
class SaveMovieProgress extends MovieDetailEvent {
  final String userId;
  final String movieId;
  final double progress;
  final double duration;

  const SaveMovieProgress({
    required this.userId,
    required this.movieId,
    required this.progress,
    required this.duration,
  });

  @override
  List<Object?> get props => [userId, movieId, progress, duration];
}

class SetUserId extends MovieDetailEvent {
  final String userId;

  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

// ✅ NEW: Event to toggle favorite status
class ToggleFavorite extends MovieDetailEvent {
  const ToggleFavorite();
}
