import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async'; // ✅ Import for StreamSubscription
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_event.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_state.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart' as fav_event;

class LiveChannelBloc extends Bloc<LiveChannelEvent, LiveChannelState> {
  final ContentService _contentService;
  final FavouritesBloc _favouritesBloc;
  late final StreamSubscription _favouritesSubscription;

  LiveChannelBloc({
    required ContentService contentService,
    required FavouritesBloc favouritesBloc,
  })  : _contentService = contentService,
        _favouritesBloc = favouritesBloc,
        super(const LiveChannelState()) {
    on<LoadLiveChannelDetail>(_onLoadLiveChannelDetail);
    on<SetUserId>(_onSetUserId);
    on<ToggleFavorite>(_onToggleFavorite);
    on<_FavouriteStatusUpdated>(_onFavouriteStatusUpdated);

    _favouritesSubscription = _favouritesBloc.stream.listen((favState) {
      if (state.channel != null) {
        final String contentId = state.channel!.id ?? '';
        if (contentId.isEmpty) return;

        final bool isCurrentlyFavorite =
            _favouritesBloc.isContentFavorite(contentId);

        add(_FavouriteStatusUpdated(isCurrentlyFavorite));
      }
    });
  }

  @override
  Future<void> close() {
    _favouritesSubscription.cancel();
    return super.close();
  }

  void _onSetUserId(SetUserId event, Emitter<LiveChannelState> emit) {
    emit(state.copyWith(userId: event.userId));
  }

  void _onFavouriteStatusUpdated(
      _FavouriteStatusUpdated event, Emitter<LiveChannelState> emit) {
    if (state.isFavorite != event.isFavorite) {
      print(
          '🔄 FavouritesBloc reported status change for channel. Updating local isFavorite to ${event.isFavorite}.');
      emit(state.copyWith(isFavorite: event.isFavorite));
    }
  }

  Future<void> _onLoadLiveChannelDetail(
    LoadLiveChannelDetail event,
    Emitter<LiveChannelState> emit,
  ) async {
    emit(state.copyWith(status: LiveChannelStatus.loading));
    try {
      final LiveChannel channel =
          await _contentService.fetchLiveChannelById(event.channelId);

      final String channelIdString = channel.id ?? '';
      final bool isFav = _favouritesBloc.isContentFavorite(channelIdString);

      emit(state.copyWith(
        status: LiveChannelStatus.loaded,
        channel: channel,
        isFavorite: isFav, // ✅ Initial fav status
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LiveChannelStatus.error,
        errorMessage: 'Failed to load live channel details. Please try again.',
      ));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<LiveChannelState> emit,
  ) async {
    final channel = state.channel;
    final userId = state.userId;

    if (channel == null || userId == null) {
      return;
    }

    final String contentId = channel.id ?? '';
    if (contentId.isEmpty) {
      print('⚠️ Toggle failed: Channel ID is null or empty.');
      return;
    }

    _favouritesBloc.add(
      fav_event.ToggleFavouriteEvent(
        contentId: contentId,
        contentType: 'live',
        name: channel.name,
        image: channel.streamIcon ?? '',
      ),
    );

    emit(state.copyWith(isFavorite: !state.isFavorite));
  }
}

class _FavouriteStatusUpdated extends LiveChannelEvent {
  final bool isFavorite;
  const _FavouriteStatusUpdated(this.isFavorite);

  @override
  List<Object?> get props => [isFavorite];
}
