import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:media_downloader/data/database/database_helper.dart';
import 'package:media_downloader/data/models/download_task_model.dart';
import 'package:media_downloader/services/download_service.dart';
import 'package:media_downloader/presentation/blocs/download/download_event.dart';
import 'package:media_downloader/presentation/blocs/download/download_state.dart';

class DownloadBloc extends Bloc<DownloadEvent, DownloadState> {
  final DownloadService downloadService;
  final DatabaseHelper databaseHelper;
  final _uuid = const Uuid();

  DownloadBloc({
    required this.downloadService,
    required this.databaseHelper,
  }) : super(DownloadLoading()) {
    on<LoadDownloadsEvent>(_onLoadDownloads);
    on<StartDownloadEvent>(_onStartDownload);
    on<PauseDownloadEvent>(_onPauseDownload);
    on<ResumeDownloadEvent>(_onResumeDownload);
    on<CancelDownloadEvent>(_onCancelDownload);
    on<RetryDownloadEvent>(_onRetryDownload);
    on<DeleteDownloadEvent>(_onDeleteDownload);
    on<UpdateDownloadProgressEvent>(_onUpdateProgress);
  }

  Future<void> _onLoadDownloads(
    LoadDownloadsEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      emit(DownloadLoading());
      final downloads = await databaseHelper.getAllDownloads();
      emit(DownloadLoaded(downloads: downloads));
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onStartDownload(
    StartDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      final now = DateTime.now().toIso8601String();
      final task = DownloadTaskModel(
        id: _uuid.v4(),
        url: event.url,
        realDownloadUrl: event.realDownloadUrl,
        title: event.title,
        thumbnail: event.thumbnail,
        type: event.type,
        quality: event.quality,
        fileSize: event.fileSize,
        status: 'queued',
        createdAt: now,
        updatedAt: now,
        isAudioOnly: event.isAudioOnly ? 1 : 0,
      );

      await databaseHelper.insertDownload(task);
      add(LoadDownloadsEvent());

      await downloadService.startDownload(
        task: task,
        onProgress: (progress, received, total) {
          add(UpdateDownloadProgressEvent(
            taskId: task.id,
            progress: progress,
            downloadedBytes: received,
            totalBytes: total,
          ));
        },
        onComplete: () {
          add(LoadDownloadsEvent());
        },
        onError: (error) {
          add(LoadDownloadsEvent());
        },
      );
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onPauseDownload(
    PauseDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      await downloadService.pauseDownload(event.taskId);
      add(LoadDownloadsEvent());
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onResumeDownload(
    ResumeDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      final task = await databaseHelper.getDownloadById(event.taskId);
      if (task != null) {
        await downloadService.startDownload(
          task: task,
          onProgress: (progress, received, total) {
            add(UpdateDownloadProgressEvent(
              taskId: task.id,
              progress: progress,
              downloadedBytes: received,
              totalBytes: total,
            ));
          },
          onComplete: () {
            add(LoadDownloadsEvent());
          },
          onError: (error) {
            add(LoadDownloadsEvent());
          },
        );
      }
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onCancelDownload(
    CancelDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      await downloadService.cancelDownload(event.taskId);
      add(LoadDownloadsEvent());
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onRetryDownload(
    RetryDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      final task = await databaseHelper.getDownloadById(event.taskId);
      if (task != null) {
        final resetTask = task.copyWith(
          status: 'queued',
          progress: 0.0,
          downloadedBytes: 0,
          errorMessage: null,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await databaseHelper.updateDownload(resetTask);
        add(LoadDownloadsEvent());

        await downloadService.startDownload(
          task: resetTask,
          onProgress: (progress, received, total) {
            add(UpdateDownloadProgressEvent(
              taskId: resetTask.id,
              progress: progress,
              downloadedBytes: received,
              totalBytes: total,
            ));
          },
          onComplete: () {
            add(LoadDownloadsEvent());
          },
          onError: (error) {
            add(LoadDownloadsEvent());
          },
        );
      }
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onDeleteDownload(
    DeleteDownloadEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      await downloadService.deleteDownload(event.taskId);
      add(LoadDownloadsEvent());
    } catch (e) {
      emit(DownloadError(message: e.toString()));
    }
  }

  Future<void> _onUpdateProgress(
    UpdateDownloadProgressEvent event,
    Emitter<DownloadState> emit,
  ) async {
    if (state is DownloadLoaded) {
      final currentState = state as DownloadLoaded;
      final updatedDownloads = currentState.downloads.map((task) {
        if (task.id == event.taskId) {
          return task.copyWith(
            progress: event.progress,
            downloadedBytes: event.downloadedBytes,
            status: 'downloading',
          );
        }
        return task;
      }).toList();
      emit(DownloadLoaded(downloads: updatedDownloads));
    }
  }
}
