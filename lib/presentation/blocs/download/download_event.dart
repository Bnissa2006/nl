import 'package:equatable/equatable.dart';

abstract class DownloadEvent extends Equatable {
  const DownloadEvent();

  @override
  List<Object?> get props => [];
}

class LoadDownloadsEvent extends DownloadEvent {}

class StartDownloadEvent extends DownloadEvent {
  final String url;
  final String? realDownloadUrl;
  final String? title;
  final String? thumbnail;
  final String type;
  final String? quality;
  final int? fileSize;
  final bool isAudioOnly;

  const StartDownloadEvent({
    required this.url,
    this.realDownloadUrl,
    this.title,
    this.thumbnail,
    required this.type,
    this.quality,
    this.fileSize,
    this.isAudioOnly = false,
  });

  @override
  List<Object?> get props =>
      [url, realDownloadUrl, title, thumbnail, type, quality, fileSize, isAudioOnly];
}

class PauseDownloadEvent extends DownloadEvent {
  final String taskId;

  const PauseDownloadEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class ResumeDownloadEvent extends DownloadEvent {
  final String taskId;

  const ResumeDownloadEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class CancelDownloadEvent extends DownloadEvent {
  final String taskId;

  const CancelDownloadEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class RetryDownloadEvent extends DownloadEvent {
  final String taskId;

  const RetryDownloadEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class DeleteDownloadEvent extends DownloadEvent {
  final String taskId;

  const DeleteDownloadEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class UpdateDownloadProgressEvent extends DownloadEvent {
  final String taskId;
  final double progress;
  final int downloadedBytes;
  final int totalBytes;

  const UpdateDownloadProgressEvent({
    required this.taskId,
    required this.progress,
    required this.downloadedBytes,
    required this.totalBytes,
  });

  @override
  List<Object?> get props => [taskId, progress, downloadedBytes, totalBytes];
}
