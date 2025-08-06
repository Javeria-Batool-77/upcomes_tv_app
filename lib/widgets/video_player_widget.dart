import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:upcomes_tv_app/services/continue_watching_service.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String url;
  final String? posterUrl;
  final String userId;
  final String contentId;
  final bool isLive;

  const VideoPlayerWidget({
    Key? key,
    required this.url,
    required this.userId,
    required this.contentId,
    this.posterUrl,
    this.isLive = false,
  }) : super(key: key);

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  VlcPlayerController? _vlcController;
  Timer? _progressTimer;
  bool _vlcInitialized = false;

  bool get _useVlc {
    final extension = widget.url.split('.').last.toLowerCase();
    return extension == 'mkv' || extension == 'ts';
  }

  @override
  void initState() {
    super.initState();
    print('🎬 VideoPlayerWidget initialized for URL: ${widget.url}');
    print('🎞 Detected player type: ${_useVlc ? "VLC" : "Chewie"}');

    if (_useVlc) {
      // ✅ VLC player initialization
      _vlcController = VlcPlayerController.network(
        widget.url,
        hwAcc: HwAcc.full,
        autoPlay: true,
        options: VlcPlayerOptions(),
      );

      _vlcController!.addListener(() {
        final isInitialized = _vlcController!.value.isInitialized;
        if (isInitialized && !_vlcInitialized) {
          print('🟢 VLC initialized — starting progress tracking...');
          _vlcInitialized = true;
          _startVlcProgressTimer();
        }
      });
    } else {
      // ✅ Chewie (video_player) initialization
      print('⚙️ Starting Chewie (VideoPlayer) initialization...');
      _videoPlayerController =
          VideoPlayerController.networkUrl(Uri.parse(widget.url))
            ..initialize().then((_) {
              if (!mounted) return;
              print('✅ Chewie VideoPlayer initialized successfully!');
              _chewieController = ChewieController(
                videoPlayerController: _videoPlayerController!,
                autoPlay: true,
                looping: false,
                errorBuilder: (context, error) => Center(
                  child: Text(
                    'Error playing video: $error',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
              print('🎮 Chewie controller ready — starting playback...');
              _startChewieProgressTimer();
              setState(() {});
            }).catchError((e) {
              print('❌ Chewie initialization failed: $e');
            });
    }
  }

  // 🔹 Chewie progress timer
  void _startChewieProgressTimer() {
    if (widget.isLive) return;
    print('⏱ Starting Chewie progress save timer...');
    _progressTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (_videoPlayerController != null &&
          _videoPlayerController!.value.isInitialized) {
        final pos = _videoPlayerController!.value.position.inSeconds.toDouble();
        final dur =
            _videoPlayerController!.value.duration.inSeconds.toDouble();
        print('💾 Saving Chewie progress: $pos / $dur');
        await _saveProgress(pos, dur);
      }
    });
  }

  // 🔹 VLC progress timer
  void _startVlcProgressTimer() {
    if (widget.isLive) return;
    print('⏱ Starting VLC progress save timer...');
    _progressTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      _saveVlcProgress();
    });
  }

  void _saveVlcProgress() async {
    if (_vlcController == null || !_vlcController!.value.isInitialized) return;
    final pos = (_vlcController!.value.position?.inSeconds ?? 0).toDouble();
    final dur = widget.isLive
        ? 1.0
        : (_vlcController!.value.duration?.inSeconds ?? 1).toDouble();
    print('💾 Saving VLC progress: $pos / $dur');
    await _saveProgress(pos, dur);
  }

  Future<void> _saveProgress(double progress, double duration) async {
    try {
      await ContinueWatchingService.saveProgress(
        userId: widget.userId,
        contentId: widget.contentId,
        progress: progress,
        duration: duration,
      );
    } catch (e) {
      print('⚠️ Failed to save progress: $e');
    }
  }

  @override
  void dispose() {
    print('🧹 Disposing video controllers...');
    _progressTimer?.cancel();
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _vlcController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_useVlc) {
      print('🎥 Building VLC player widget...');
      return VlcPlayer(
        controller: _vlcController!,
        aspectRatio: 16 / 9,
        placeholder: _buildPlaceholder(),
      );
    } else {
      if (_chewieController != null &&
          _chewieController!.videoPlayerController.value.isInitialized) {
        print('▶️ Rendering Chewie player...');
        return Chewie(controller: _chewieController!);
      } else {
        print('⏳ Waiting for Chewie initialization...');
        return _buildPlaceholder();
      }
    }
  }

  Widget _buildPlaceholder() {
    return widget.posterUrl != null
        ? Image.network(
            widget.posterUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Center(child: Icon(Icons.tv, color: Colors.white)),
          )
        : const Center(child: CircularProgressIndicator());
  }
}
