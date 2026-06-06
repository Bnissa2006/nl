import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ytdlp_plugin/flutter_ytdlp_plugin.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_event.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_state.dart';

class MediaDetectionBloc
    extends Bloc<MediaDetectionEvent, MediaDetectionState> {
  static final RegExp _videoUrlPattern = RegExp(
    r'(youtube\.com|youtu\.be|vimeo\.com|dailymotion\.com|facebook\.com/.*video|twitter\.com|x\.com|instagram\.com|tiktok\.com)',
    caseSensitive: false,
  );

  MediaDetectionBloc() : super(MediaDetectionEmpty()) {
    on<DetectMediaEvent>(_onDetectMedia);
    on<ClearDetectedMediaEvent>(_onClearDetected);
  }

  bool _isVideoUrl(String url) {
    return _videoUrlPattern.hasMatch(url);
  }

  String _extractVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;

    if (uri.host.contains('youtube.com')) {
      return uri.queryParameters['v'] ?? url;
    } else if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : url;
    }
    return url;
  }

  Future<void> _onDetectMedia(
    DetectMediaEvent event,
    Emitter<MediaDetectionState> emit,
  ) async {
    if (!_isVideoUrl(event.url)) {
      emit(MediaDetectionEmpty());
      return;
    }

    emit(MediaDetectionLoading());

    try {
      final videoId = _extractVideoId(event.url);

      final status = await FlutterYtdlpPlugin.checkStatus(videoId);
      if (status['available'] != true) {
        emit(MediaDetectionEmpty());
        return;
      }

      final result = await FlutterYtdlpPlugin.getMuxedStreams(
        videoId,
        videoQuality: '1080p',
        audioBitrate: 192,
        includeVideo: true,
        includeAudio: true,
      );

      final videoStreams = (result['video'] as List<dynamic>?)
              ?.map((e) => MediaStream.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [];

      final audioStreams = (result['audio'] as List<dynamic>?)
              ?.map((e) => MediaStream.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [];

      if (videoStreams.isEmpty && audioStreams.isEmpty) {
        emit(MediaDetectionEmpty());
        return;
      }

      emit(MediaDetectionLoaded(
        media: DetectedMedia(
          sourceUrl: event.url,
          title: null,
          thumbnail: null,
          duration: result['duration'] as int?,
          videoStreams: videoStreams,
          audioStreams: audioStreams,
        ),
      ));
    } catch (e) {
      emit(MediaDetectionError(message: e.toString()));
    }
  }

  void _onClearDetected(
    ClearDetectedMediaEvent event,
    Emitter<MediaDetectionState> emit,
  ) {
    emit(MediaDetectionEmpty());
  }
}
