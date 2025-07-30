// lib/blocs/continue_watching_bloc/continue_watching_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'continue_watching_event.dart';
import 'continue_watching_state.dart';
import 'package:upcomes_tv_app/services/continue_watching_service.dart';

class ContinueWatchingBloc extends Bloc<ContinueWatchingEvent, ContinueWatchingState> {
  ContinueWatchingBloc() : super(const ContinueWatchingState()) {
    on<LoadContinueWatching>(_onLoadContinueWatching);
    on<SetUserId>(_onSetUserId);
  }

  // Set user ID and optionally load the list
  void _onSetUserId(SetUserId event, Emitter<ContinueWatchingState> emit) {
    emit(state.copyWith(userId: event.userId));
    add(LoadContinueWatching());
  }

  // Load the continue watching list for the current user
  Future<void> _onLoadContinueWatching(
      LoadContinueWatching event, Emitter<ContinueWatchingState> emit) async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) {
      emit(state.copyWith(
          status: ContinueWatchingStatus.error,
          errorMessage: "User ID not set"));
      return;
    }

    emit(state.copyWith(status: ContinueWatchingStatus.loading));
    try {
      final items = await ContinueWatchingService.getUserContinueWatching(userId);
      emit(state.copyWith(
        status: ContinueWatchingStatus.loaded,
        items: items,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ContinueWatchingStatus.error,
        errorMessage: "Failed to load continue watching list.",
      ));
    }
  }
}
