import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/presentation/blocs/player/player_event.dart';
import 'package:media_downloader/presentation/blocs/player/player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(PlayerLoading()) {
    on<InitializePlayerEvent>(_onInitialize);
    on<PlayEvent>(_onPlay);
    on<PausePlayerEvent>(_onPause);
    on<SetPlaybackSpeedEvent>(_onSetSpeed);
    on<ToggleFullScreenEvent>(_onToggleFullScreen);
    on<DisposePlayerEvent>(_onDispose);
  }

  Future<void> _onInitialize(
    InitializePlayerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      emit(PlayerLoading());
      final file = File(event.filePath);
      if (!await file.exists()) {
        emit(const PlayerError(message: 'File not found'));
        return;
      }
      emit(PlayerLoaded(filePath: event.filePath));
    } catch (e) {
      emit(PlayerError(message: e.toString()));
    }
  }

  void _onPlay(PlayEvent event, Emitter<PlayerState> emit) {
    if (state is PlayerLoaded) {
      emit((state as PlayerLoaded).copyWith(isPlaying: true));
    }
  }

  void _onPause(PausePlayerEvent event, Emitter<PlayerState> emit) {
    if (state is PlayerLoaded) {
      emit((state as PlayerLoaded).copyWith(isPlaying: false));
    }
  }

  void _onSetSpeed(SetPlaybackSpeedEvent event, Emitter<PlayerState> emit) {
    if (state is PlayerLoaded) {
      emit((state as PlayerLoaded).copyWith(playbackSpeed: event.speed));
    }
  }

  void _onToggleFullScreen(
    ToggleFullScreenEvent event,
    Emitter<PlayerState> emit,
  ) {
    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(isFullScreen: !currentState.isFullScreen));
    }
  }

  void _onDispose(DisposePlayerEvent event, Emitter<PlayerState> emit) {
    emit(PlayerLoading());
  }
}
