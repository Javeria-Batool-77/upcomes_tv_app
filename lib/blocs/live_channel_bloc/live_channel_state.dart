import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';

enum LiveChannelStatus { initial, loading, loaded, error }

class LiveChannelState extends Equatable {
  final LiveChannelStatus status;
  final LiveChannel? channel;
  final String? errorMessage;
  final String? userId;
  final bool isFavorite; // ✅ Track favorite status

  const LiveChannelState({
    this.status = LiveChannelStatus.initial,
    this.channel,
    this.errorMessage,
    this.userId,
    this.isFavorite = false, // ✅ Default false
  });

  LiveChannelState copyWith({
    LiveChannelStatus? status,
    LiveChannel? channel,
    String? errorMessage,
    String? userId,
    bool? isFavorite,
  }) {
    return LiveChannelState(
      status: status ?? this.status,
      channel: channel ?? this.channel,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
      isFavorite: isFavorite ?? this.isFavorite, // ✅
    );
  }

  @override
  List<Object?> get props => [status, channel, errorMessage, userId, isFavorite];
}
