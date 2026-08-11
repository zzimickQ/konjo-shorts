import 'package:better_native_video_player/better_native_video_player.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';

import '../../data/models/episode.dart';
import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';

class PlayerArgs {
  const PlayerArgs({required this.movie, required this.episode});

  final Movie movie;
  final Episode episode;
}

/// Full-screen native HLS player wrapped in a black cinema frame.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.args});

  final PlayerArgs args;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final NativeVideoPlayerController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final args = widget.args;
    _controller = NativeVideoPlayerController(
      id: args.episode.id.hashCode,
      autoPlay: true,
      showNativeControls: true,
      mediaInfo: NativeVideoPlayerMediaInfo(
        title: args.episode.title,
        subtitle: '${args.movie.title} — Ep ${args.episode.number}',
        artworkUrl: args.movie.backdropUrl != null
            ? MovieRepository.absoluteMediaUrl(args.movie.backdropUrl!)
            : null,
      ),
    );

    _controller.addActivityListener(_onActivityEvent);

    try {
      await _controller.initialize();
      await _controller.loadUrl(
        url: MovieRepository.absoluteMediaUrl(args.episode.hlsUrl),
        headers: const {'Accept': 'application/vnd.apple.mpegurl'},
      );
      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  void _onActivityEvent(PlayerActivityEvent event) {
    if (event.state == PlayerActivityState.error && mounted) {
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeActivityListener(_onActivityEvent);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: NativeVideoPlayer(controller: _controller)),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          if (_failed)
            const Center(
              child: Icon(
                Icons.error_outline_rounded,
                color: AppColors.red,
                size: 48,
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.85),
                    Colors.transparent,
                  ],
                ),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top,
                left: MediaQuery.of(context).padding.left,
                bottom: 12,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          args.episode.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${args.movie.title} — ${args.episode.number}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
