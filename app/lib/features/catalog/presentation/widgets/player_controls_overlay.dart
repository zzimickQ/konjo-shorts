import 'dart:async';

import 'package:better_native_video_player/better_native_video_player.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../../data/models/episode.dart';
import '../../data/models/movie.dart';

/// Fully custom Flutter playback controls rendered above the native player.
///
/// The native player controls are hidden (`showNativeControls: false`); this
/// overlay provides play/pause, ±10s skip, replay, a seek bar with buffered
/// progress, time labels and a playback-speed picker — all built with Flutter
/// widgets. Fade in/out and tap-to-toggle are handled by the parent
/// [NativeVideoPlayer]; controls stay pinned while paused/buffering and
/// auto-hide while playing.
class PlayerControlsOverlay extends StatefulWidget {
  const PlayerControlsOverlay({
    super.key,
    required this.movie,
    required this.episode,
    required this.controller,
  });

  final Movie movie;
  final Episode episode;
  final NativeVideoPlayerController controller;

  @override
  State<PlayerControlsOverlay> createState() => _PlayerControlsOverlayState();
}

class _PlayerControlsOverlayState extends State<PlayerControlsOverlay> {
  static const List<double> _availableSpeeds = [
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
  ];

  bool _isSeeking = false;
  Duration? _targetSeekPosition;
  Duration _currentPosition = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _bufferedPosition = Duration.zero;
  PlayerActivityState _activityState = PlayerActivityState.idle;
  double _currentSpeed = 1.0;

  StreamSubscription<Duration>? _bufferedPositionSubscription;
  StreamSubscription<double>? _speedSubscription;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    controller.addActivityListener(_handleActivityEvent);
    controller.addControlListener(_handleControlEvent);
    _bufferedPositionSubscription = controller.bufferedPositionStream.listen(
      _handleBufferedPositionChanged,
    );
    _speedSubscription = controller.speedStream.listen(_handleSpeedChanged);

    _currentPosition = controller.currentPosition;
    _duration = controller.duration;
    _bufferedPosition = controller.bufferedPosition;
    _currentSpeed = controller.speed;

    // Pin the controls until the player reports a state (the plugin's
    // auto-hide timer is armed as soon as the overlay mounts).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.lockOverlay();
      }
    });
  }

  @override
  void dispose() {
    final controller = widget.controller;
    controller.removeActivityListener(_handleActivityEvent);
    controller.removeControlListener(_handleControlEvent);
    _bufferedPositionSubscription?.cancel();
    _speedSubscription?.cancel();
    super.dispose();
  }

  void _handleActivityEvent(PlayerActivityEvent event) {
    if (!mounted) {
      return;
    }
    setState(() => _activityState = event.state);

    // Keep controls pinned while paused/buffering/completed; let them
    // auto-hide during playback.
    if (event.state == PlayerActivityState.playing) {
      widget.controller.unlockOverlay();
    } else {
      widget.controller.lockOverlay();
    }
  }

  void _handleControlEvent(PlayerControlEvent event) {
    if (!mounted || event.state != PlayerControlState.timeUpdated) {
      return;
    }

    final newPosition = widget.controller.currentPosition;

    // While a seek is landing, ignore stale position updates until the
    // native player reaches the requested target.
    if (_targetSeekPosition != null) {
      final difference =
          (newPosition.inMilliseconds - _targetSeekPosition!.inMilliseconds)
              .abs();
      if (difference < 200) {
        setState(() {
          _isSeeking = false;
          _targetSeekPosition = null;
          _currentPosition = newPosition;
          _duration = widget.controller.duration;
        });
      }
      return;
    }

    if (!_isSeeking) {
      setState(() {
        _currentPosition = newPosition;
        _duration = widget.controller.duration;
      });
    }
  }

  void _handleBufferedPositionChanged(Duration buffered) {
    if (!mounted || _isSeeking) {
      return;
    }
    setState(() => _bufferedPosition = buffered);
  }

  void _handleSpeedChanged(double speed) {
    if (!mounted) {
      return;
    }
    setState(() => _currentSpeed = speed);
  }

  void _onSeekStart(double value) {
    setState(() {
      _isSeeking = true;
      _currentPosition = Duration(milliseconds: value.toInt());
    });
  }

  void _onSeekChange(double value) {
    if (_isSeeking && _duration.inMilliseconds > 0) {
      setState(() {
        _currentPosition = Duration(milliseconds: value.toInt());
      });
    }
  }

  void _onSeekEnd(double value) {
    final target = Duration(milliseconds: value.toInt());
    if (_duration.inMilliseconds > 0) {
      setState(() {
        _targetSeekPosition = target;
        _currentPosition = target;
      });
      widget.controller.seekTo(target);
    } else {
      setState(() {
        _isSeeking = false;
        _targetSeekPosition = null;
      });
    }
  }

  void _skip(int seconds) {
    final target = _currentPosition + Duration(seconds: seconds);
    widget.controller.seekTo(target < Duration.zero ? Duration.zero : target);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  String _formatSpeed(double speed) {
    if (speed == speed.roundToDouble()) {
      return '${speed.round()}';
    }
    return speed.toString().replaceFirst(RegExp(r'\.0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _activityState == PlayerActivityState.playing;
    final isCompleted = _activityState == PlayerActivityState.completed;
    final isBuffering =
        _activityState == PlayerActivityState.buffering ||
        _activityState == PlayerActivityState.loading;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.28, 0.72, 1.0],
          colors: [
            Colors.black.withValues(alpha: 0.85),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.9),
          ],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBar(context),
            ),
            Center(
              child: _buildCenterControls(isPlaying, isCompleted, isBuffering),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomBar(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 16, bottom: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.episode.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${widget.movie.title} — ${widget.episode.number}',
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
    );
  }

  Widget _buildCenterControls(
    bool isPlaying,
    bool isCompleted,
    bool isBuffering,
  ) {
    if (isBuffering) {
      return _circularShell(
        child: const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Colors.white,
          ),
        ),
      );
    }

    if (isCompleted) {
      return _circularShell(
        child: IconButton(
          onPressed: () {
            widget.controller.seekTo(Duration.zero);
            widget.controller.play();
          },
          icon: const Icon(Icons.replay_rounded, color: Colors.white, size: 40),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => _skip(-10),
          icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
          iconSize: 30,
        ),
        _circularShell(
          child: IconButton(
            onPressed: isPlaying
                ? widget.controller.pause
                : widget.controller.play,
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
            padding: EdgeInsets.zero,
          ),
        ),
        IconButton(
          onPressed: () => _skip(10),
          icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
          iconSize: 30,
        ),
      ],
    );
  }

  Widget _circularShell({required Widget child}) {
    return Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        color: Colors.black45,
        shape: BoxShape.circle,
      ),
      child: Center(child: child),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final hasDuration = _duration.inMilliseconds > 0;
    final maxMs = hasDuration ? _duration.inMilliseconds.toDouble() : 1.0;
    final value = hasDuration
        ? _currentPosition.inMilliseconds.toDouble().clamp(0.0, maxMs)
        : 0.0;
    final buffered = hasDuration
        ? _bufferedPosition.inMilliseconds.toDouble().clamp(0.0, maxMs)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: 8,
            children: [
              Text(
                _formatDuration(_currentPosition),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                    secondaryActiveTrackColor: Colors.white.withValues(
                      alpha: 0.4,
                    ),
                    thumbColor: Colors.white,
                    overlayColor: AppColors.primary.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: value,
                    secondaryTrackValue: buffered,
                    min: 0,
                    max: maxMs,
                    onChangeStart: hasDuration ? _onSeekStart : null,
                    onChanged: hasDuration ? _onSeekChange : null,
                    onChangeEnd: hasDuration ? _onSeekEnd : null,
                  ),
                ),
              ),
              Text(
                _formatDuration(_duration),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: TextButton.icon(
                onPressed: _showSpeedSelector,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.speed_rounded, size: 16),
                label: Text(
                  '${_formatSpeed(_currentSpeed)}x',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSpeedSelector() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      useRootNavigator: false,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.playerPlaybackSpeed,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(color: AppColors.outline, height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final speed in _availableSpeeds)
                      ListTile(
                        title: Text(
                          '${_formatSpeed(speed)}x',
                          style: TextStyle(
                            color: speed == _currentSpeed
                                ? AppColors.gold
                                : Colors.white,
                            fontWeight: speed == _currentSpeed
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: speed == _currentSpeed
                            ? const Icon(Icons.check, color: AppColors.gold)
                            : null,
                        onTap: () async {
                          await widget.controller.setSpeed(speed);
                          if (!context.mounted) {
                            return;
                          }
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
