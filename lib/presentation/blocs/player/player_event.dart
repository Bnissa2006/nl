import 'package:equatable/equatable.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class InitializePlayerEvent extends PlayerEvent {
  final String filePath;

  const InitializePlayerEvent({required this.filePath});

  @override
  List<Object?> get props => [filePath];
}

class PlayEvent extends PlayerEvent {}

class PausePlayerEvent extends PlayerEvent {}

class SeekEvent extends PlayerEvent {
  final Duration position;

  const SeekEvent({required this.position});

  @override
  List<Object?> get props => [position];
}

class SetPlaybackSpeedEvent extends PlayerEvent {
  final double speed;

  const SetPlaybackSpeedEvent({required this.speed});

  @override
  List<Object?> get props => [speed];
}

class ToggleFullScreenEvent extends PlayerEvent {}

class DisposePlayerEvent extends PlayerEvent {}
