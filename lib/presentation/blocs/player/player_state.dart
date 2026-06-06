import 'package:equatable/equatable.dart';

abstract class PlayerState extends Equatable {
  const PlayerState();

  @override
  List<Object?> get props => [];
}

class PlayerLoading extends PlayerState {}

class PlayerLoaded extends PlayerState {
  final String filePath;
  final bool isPlaying;
  final double playbackSpeed;
  final bool isFullScreen;

  const PlayerLoaded({
    required this.filePath,
    this.isPlaying = false,
    this.playbackSpeed = 1.0,
    this.isFullScreen = false,
  });

  PlayerLoaded copyWith({
    String? filePath,
    bool? isPlaying,
    double? playbackSpeed,
    bool? isFullScreen,
  }) {
    return PlayerLoaded(
      filePath: filePath ?? this.filePath,
      isPlaying: isPlaying ?? this.isPlaying,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isFullScreen: isFullScreen ?? this.isFullScreen,
    );
  }

  @override
  List<Object?> get props => [filePath, isPlaying, playbackSpeed, isFullScreen];
}

class PlayerError extends PlayerState {
  final String message;

  const PlayerError({required this.message});

  @override
  List<Object?> get props => [message];
}
