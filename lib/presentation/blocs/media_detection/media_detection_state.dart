import 'package:equatable/equatable.dart';

class MediaStream {
  final String url;
  final String? ext;
  final String? resolution;
  final int? height;
  final int? width;
  final double? bitrate;
  final String? codec;
  final int? filesize;
  final String? formatNote;
  final String? formatId;

  const MediaStream({
    required this.url,
    this.ext,
    this.resolution,
    this.height,
    this.width,
    this.bitrate,
    this.codec,
    this.filesize,
    this.formatNote,
    this.formatId,
  });

  factory MediaStream.fromMap(Map<String, dynamic> map) {
    return MediaStream(
      url: map['url'] as String? ?? '',
      ext: map['ext'] as String?,
      resolution: map['resolution'] as String?,
      height: map['height'] as int?,
      width: map['width'] as int?,
      bitrate: (map['bitrate'] as num?)?.toDouble(),
      codec: map['codec'] as String?,
      filesize: map['filesize'] as int?,
      formatNote: map['formatNote'] as String?,
      formatId: map['formatId'] as String?,
    );
  }
}

class DetectedMedia {
  final String sourceUrl;
  final String? title;
  final String? thumbnail;
  final int? duration;
  final List<MediaStream> videoStreams;
  final List<MediaStream> audioStreams;

  const DetectedMedia({
    required this.sourceUrl,
    this.title,
    this.thumbnail,
    this.duration,
    this.videoStreams = const [],
    this.audioStreams = const [],
  });
}

abstract class MediaDetectionState extends Equatable {
  const MediaDetectionState();

  @override
  List<Object?> get props => [];
}

class MediaDetectionLoading extends MediaDetectionState {}

class MediaDetectionLoaded extends MediaDetectionState {
  final DetectedMedia media;

  const MediaDetectionLoaded({required this.media});

  @override
  List<Object?> get props => [media];
}

class MediaDetectionEmpty extends MediaDetectionState {}

class MediaDetectionError extends MediaDetectionState {
  final String message;

  const MediaDetectionError({required this.message});

  @override
  List<Object?> get props => [message];
}
