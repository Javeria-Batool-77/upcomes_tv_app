// lib/blocs/continue_watching_bloc/continue_watching_event.dart
import 'package:equatable/equatable.dart';

abstract class ContinueWatchingEvent extends Equatable {
  const ContinueWatchingEvent();

  @override
  List<Object?> get props => [];
}

// Load the continue watching list
class LoadContinueWatching extends ContinueWatchingEvent {}

// Set the current user ID
class SetUserId extends ContinueWatchingEvent {
  final String userId;

  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}
