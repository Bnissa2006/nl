import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:media_downloader/presentation/blocs/player/player_bloc.dart';
import 'package:media_downloader/presentation/blocs/player/player_event.dart';

class PlayerScreen extends StatefulWidget {
  final String filePath;
  final String? title;

  const PlayerScreen({super.key, required this.filePath, this.title});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    context
        .read<PlayerBloc>()
        .add(InitializePlayerEvent(filePath: widget.filePath));
  }

  Future<void> _initializePlayer() async {
    _videoController = VideoPlayerController.file(File(widget.filePath));
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      showControlsOnInitialize: true,
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitUp,
      ],
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
    );

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _setPlaybackSpeed(double speed) {
    setState(() => _playbackSpeed = speed);
    _videoController?.setPlaybackSpeed(speed);
    context.read<PlayerBloc>().add(SetPlaybackSpeedEvent(speed: speed));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.title ?? 'Player',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          PopupMenuButton<double>(
            icon: const Icon(Icons.speed, color: Colors.white),
            onSelected: _setPlaybackSpeed,
            itemBuilder: (context) => [
              _speedMenuItem(0.5),
              _speedMenuItem(1.0),
              _speedMenuItem(1.5),
              _speedMenuItem(2.0),
            ],
          ),
        ],
      ),
      body: Center(
        child: _chewieController != null &&
                _videoController!.value.isInitialized
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }

  PopupMenuItem<double> _speedMenuItem(double speed) {
    return PopupMenuItem(
      value: speed,
      child: Row(
        children: [
          if (_playbackSpeed == speed)
            const Icon(Icons.check, size: 18)
          else
            const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text('${speed}x'),
        ],
      ),
    );
  }
}
