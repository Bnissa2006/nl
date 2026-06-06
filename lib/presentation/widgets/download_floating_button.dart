import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/blocs/download/download_bloc.dart';
import 'package:media_downloader/presentation/blocs/download/download_event.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_state.dart';
import 'package:media_downloader/presentation/widgets/quality_selector_dialog.dart';

class DownloadFloatingButton extends StatelessWidget {
  final DetectedMedia media;
  final String sourceUrl;

  const DownloadFloatingButton({
    super.key,
    required this.media,
    required this.sourceUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      onPressed: () => _showDownloadOptions(context),
      icon: const Icon(Icons.download),
      label: Text(l10n.translate('download')),
      heroTag: 'download_fab',
    );
  }

  void _showDownloadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return QualitySelectorDialog(
          media: media,
          onVideoSelected: (stream) {
            context.read<DownloadBloc>().add(StartDownloadEvent(
                  url: sourceUrl,
                  realDownloadUrl: stream.url,
                  title: media.title,
                  thumbnail: media.thumbnail,
                  type: 'video',
                  quality: stream.formatNote ?? '${stream.height}p',
                  fileSize: stream.filesize,
                ));
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)
                    .translate('download_started')),
              ),
            );
          },
          onAudioSelected: (stream) {
            context.read<DownloadBloc>().add(StartDownloadEvent(
                  url: sourceUrl,
                  realDownloadUrl: stream.url,
                  title: media.title,
                  thumbnail: media.thumbnail,
                  type: 'audio',
                  quality: '${stream.bitrate?.toInt() ?? 128}kbps',
                  fileSize: stream.filesize,
                  isAudioOnly: true,
                ));
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)
                    .translate('download_started')),
              ),
            );
          },
        );
      },
    );
  }
}
