import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_bloc.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_event.dart';
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_state.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';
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
    return BlocProvider.value(
      value: BlocProvider.of<LiveChannelBloc>(context)..add(LoadLiveChannelDetail(id)),
      child: LiveChannelDetailView(contentId: id),
    );
  }
}

class LiveChannelDetailView extends StatefulWidget {
  final String contentId;

  const LiveChannelDetailView({Key? key, required this.contentId}) : super(key: key);

  @override
  _LiveChannelDetailViewState createState() => _LiveChannelDetailViewState();
}

class _LiveChannelDetailViewState extends State<LiveChannelDetailView> {
  LiveChannel? channel;
  bool _isPlayerActive = false;

  Color get primary => Theme.of(context).primaryColor;

  Widget _buildPosterWithPlay(BuildContext context, String? poster) {
    return Stack(
      fit: StackFit.expand,
      children: [
        (poster != null && poster.isNotEmpty)
            ? Image.network(poster, fit: BoxFit.cover)
            : Container(color: Colors.black26),

        Center(
          child: Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white.withOpacity(0.95),
            size: 82,
          ),
        ),
      ],
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primary.withOpacity(0.95)),
          const SizedBox(width: 12),
          Text(title, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<LiveChannelBloc, LiveChannelState>(
          listener: (context, state) {
            if (state.status == LiveChannelStatus.loaded) {
              setState(() => channel = state.channel);
            } else if (state.status == LiveChannelStatus.error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Failed to load channel.')),
              );
            }
          },
          builder: (context, state) {
            if (state.status == LiveChannelStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (channel == null) return const SizedBox.shrink();

            final userId = state.userId ?? '';
            final isFavorite = state.isFavorite;
            final liveChannelBloc = context.read<LiveChannelBloc>();

            return SingleChildScrollView(
              child: Column(
                children: [
                  /// 🔹 PLAYER / POSTER + BACK (fixed order)
                  SizedBox(
                    height: 260,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        /// Poster or Player (bottom layer)
                        _isPlayerActive
                            ? VideoPlayerWidget(
                                url: channel!.streamUrl ?? '',
                                posterUrl: channel!.streamIcon,
                                userId: userId,
                                contentId: channel!.id ?? '',
                                isLive: true,
                              )
                            : _buildPosterWithPlay(context, channel!.streamIcon),

                        /// Tap-to-play overlay (Middle layer)
                        if (!_isPlayerActive)
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: () => setState(() => _isPlayerActive = true),
                            ),
                          ),

                        /// ✅ Back button (Top layer) — now always clickable
                        Positioned(
                          top: 12,
                          left: 12,
                          child: CircleAvatar(
                            backgroundColor: Colors.black.withOpacity(0.45),
                            radius: 20,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.arrow_back, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// Title + Favorite
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                channel!.name,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white.withOpacity(0.95),
                                    ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => liveChannelBloc.add(const ToggleFavorite()),
                              child: Icon(
                                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                size: 28,
                                color: isFavorite ? primary : Colors.white70,
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 24),

                        /// Details Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.13),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: primary.withOpacity(0.25), width: 1),
                          ),
                          child: Column(
                            children: [
                              detailRow("Category", channel!.categoryName ?? "N/A", Icons.category_outlined),
                              detailRow("Stream Type", channel!.streamType.toUpperCase(), Icons.live_tv_rounded),
                              detailRow("Added",
                                  channel!.added?.toLocal().toString().split(' ')[0] ?? "N/A",
                                  Icons.calendar_month_outlined),
                              detailRow("Last Updated",
                                  channel!.lastUpdated?.toLocal().toString().split(' ')[0] ?? "N/A",
                                  Icons.update_outlined),
                              detailRow(
                                  "Audience",
                                  channel!.isAdult ? "18+ Adult Only" : "General Audience",
                                  channel!.isAdult ? Icons.block : Icons.family_restroom_outlined),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
