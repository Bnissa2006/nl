import 'package:equatable/equatable.dart';

abstract class MediaDetectionEvent extends Equatable {
  const MediaDetectionEvent();

  @override
  List<Object?> get props => [];
}

class DetectMediaEvent extends MediaDetectionEvent {
  final String url;

  const DetectMediaEvent({required this.url});

  @override
  List<Object?> get props => [url];
}

class ClearDetectedMediaEvent extends MediaDetectionEvent {}
