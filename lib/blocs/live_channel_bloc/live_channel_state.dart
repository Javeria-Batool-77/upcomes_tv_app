// lib/blocs/live_channel_bloc/live_channel_state.dart

import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';

enum LiveChannelStatus { initial, loading, loaded, error }

class LiveChannelState extends Equatable {
  final LiveChannelStatus status;
  final LiveChannel? channel;
  final String? errorMessage;
  final String? userId; // ✅ added userId support

  const LiveChannelState({
    this.status = LiveChannelStatus.initial,
    this.channel,
    this.errorMessage,
    this.userId,
  });

  LiveChannelState copyWith({
    LiveChannelStatus? status,
    LiveChannel? channel,
    String? errorMessage,
    String? userId,
  }) {
    return LiveChannelState(
      status: status ?? this.status,
      channel: channel ?? this.channel,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [status, channel, errorMessage, userId];
}
