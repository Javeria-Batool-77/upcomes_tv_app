// lib/blocs/live_channel_bloc/live_channel_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_event.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';

class LiveChannelBloc extends Bloc<LiveChannelEvent, LiveChannelState> {
  final ContentService _contentService;

  LiveChannelBloc({required ContentService contentService})
      : _contentService = contentService,
        super(const LiveChannelState()) {
    on<LoadLiveChannelDetail>(_onLoadLiveChannelDetail);
    on<SetUserId>(_onSetUserId); // ✅ new
  }

  // ✅ Store user ID in state
  void _onSetUserId(SetUserId event, Emitter<LiveChannelState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  // ✅ Load live channel details
  Future<void> _onLoadLiveChannelDetail(
    LoadLiveChannelDetail event,
    Emitter<LiveChannelState> emit,
  ) async {
    emit(state.copyWith(status: LiveChannelStatus.loading));

    try {
      final LiveChannel channel =
          await _contentService.fetchLiveChannelById(event.channelId);

      emit(state.copyWith(
        status: LiveChannelStatus.loaded,
        channel: channel,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LiveChannelStatus.error,
        errorMessage: 'Failed to load live channel details. Please try again.',
      ));
    }
  }
}
