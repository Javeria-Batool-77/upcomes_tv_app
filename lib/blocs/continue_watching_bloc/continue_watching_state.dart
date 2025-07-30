// lib/blocs/continue_watching_bloc/continue_watching_state.dart
import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/continue_watching_model.dart';

enum ContinueWatchingStatus { initial, loading, loaded, error }

class ContinueWatchingState extends Equatable {
  final ContinueWatchingStatus status;
  final List<ContinueWatchingItem> items;
  final String? errorMessage;
  final String? userId;

  const ContinueWatchingState({
    this.status = ContinueWatchingStatus.initial,
    this.items = const [],
    this.errorMessage,
    this.userId,
  });

  ContinueWatchingState copyWith({
    ContinueWatchingStatus? status,
    List<ContinueWatchingItem>? items,
    String? errorMessage,
    String? userId,
  }) {
    return ContinueWatchingState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage ?? '', userId ?? ''];
}
