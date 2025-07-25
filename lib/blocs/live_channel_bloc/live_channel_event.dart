// lib/blocs/live_channel_bloc/live_channel_event.dart

import 'package:equatable/equatable.dart';

abstract class LiveChannelEvent extends Equatable {
  const LiveChannelEvent();

  @override
  List<Object?> get props => [];
}

// ✅ Load channel details
class LoadLiveChannelDetail extends LiveChannelEvent {
  final String channelId;

  const LoadLiveChannelDetail(this.channelId);

  @override
  List<Object?> get props => [channelId];
}

// ✅ Set user ID
class SetUserId extends LiveChannelEvent {
  final String userId;

  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}
