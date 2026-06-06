import 'package:equatable/equatable.dart';
import 'package:media_downloader/data/models/download_task_model.dart';

abstract class DownloadState extends Equatable {
  const DownloadState();

  @override
  List<Object?> get props => [];
}

class DownloadLoading extends DownloadState {}

class DownloadLoaded extends DownloadState {
  final List<DownloadTaskModel> downloads;

  const DownloadLoaded({required this.downloads});

  @override
  List<Object?> get props => [downloads];
}

class DownloadError extends DownloadState {
  final String message;

  const DownloadError({required this.message});

  @override
  List<Object?> get props => [message];
}
