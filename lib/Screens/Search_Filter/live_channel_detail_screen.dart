import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_bloc.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_event.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_state.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/widgets/video_player_widget.dart';

class LiveChannelDetailScreen extends StatelessWidget {
  final String id;
  final String type;

  const LiveChannelDetailScreen({
    Key? key,
    required this.id,
    required this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LiveChannelBloc(contentService: ContentService())
        ..add(LoadLiveChannelDetail(id)),
      child: LiveChannelDetailView(contentId: id),
    );
  }
}

class LiveChannelDetailView extends StatefulWidget {
  final String contentId;

  const LiveChannelDetailView({Key? key, required this.contentId})
      : super(key: key);

  @override
  _LiveChannelDetailViewState createState() => _LiveChannelDetailViewState();
}

class _LiveChannelDetailViewState extends State<LiveChannelDetailView> {
  LiveChannel? channel;
  // 1. NEW STATE: Control when the video player is active
  bool _isPlayerActive = false;

  // 2. HELPER: Build the poster image with a play button overlay
  Widget _buildPosterWithPlayButton(String? imageUrl) {
    final Widget posterImage = (imageUrl != null && imageUrl.isNotEmpty)
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.live_tv, size: 80, color: Colors.grey)),
          )
        : Container(color: Colors.black12);

    return Stack(
      fit: StackFit.expand,
      children: [
        posterImage,
        // Optional: Overlay for subtle effect
        Container(
          color: Colors.black.withOpacity(0.3),
        ),
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6), // Background for the play button
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8.0),
            child: const Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 60, // Large play icon
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocConsumer<LiveChannelBloc, LiveChannelState>(
          listener: (context, state) {
            if (state.status == LiveChannelStatus.loaded) {
              setState(() {
                channel = state.channel;
                // Keep _isPlayerActive = false on initial load
              });
            }
          },
          builder: (context, state) {
            if (state.status == LiveChannelStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == LiveChannelStatus.error) {
              return Center(
                  child: Text(state.errorMessage ?? 'Failed to load live channel.'));
            }

            if (channel == null) return const SizedBox.shrink();

            final userId = state.userId ?? '';
            final streamUrl = channel!.streamUrl ?? '';
            final isLiveStream = channel!.streamType.toLowerCase() == 'live';

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_isPlayerActive && streamUrl.isNotEmpty)
                            // 3. Conditional: Show VideoPlayerWidget when active
                            VideoPlayerWidget(
                              url: streamUrl,
                              posterUrl: channel!.streamIcon ?? '',
                              userId: userId,
                              contentId: channel!.id ?? '',
                              isLive: isLiveStream,
                            )
                          else
                            // 4. Conditional: Show Poster with Play Button
                            InkWell(
                              onTap: () {
                                if (streamUrl.isNotEmpty) {
                                  setState(() {
                                    _isPlayerActive = true;
                                  });
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('No stream URL available for this channel.')),
                                  );
                                }
                              },
                              child: streamUrl.isNotEmpty
                                  ? _buildPosterWithPlayButton(channel!.streamIcon)
                                  : Center(
                                      child: Text(
                                        "No stream available",
                                        style: TextStyle(color: Colors.white, fontSize: 16),
                                      ),
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ✅ Channel Info Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          channel!.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        if ((channel!.categoryName ?? '').isNotEmpty)
                          Text('Category: ${channel!.categoryName}'),

                        const SizedBox(height: 10),

                        Text('Stream Type: ${channel!.streamType}'),

                        const SizedBox(height: 10),

                        if (channel!.tvArchive != null)
                          Text(
                              'Archive: ${channel!.tvArchive == 1 ? 'Available' : 'Not Available'}'),

                        if (channel!.tvArchiveDuration != null)
                          Text('Archive Duration: ${channel!.tvArchiveDuration} days'),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}