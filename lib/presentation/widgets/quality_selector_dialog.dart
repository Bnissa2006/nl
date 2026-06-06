import 'package:flutter/material.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_state.dart';

class QualitySelectorDialog extends StatelessWidget {
  final DetectedMedia media;
  final ValueChanged<MediaStream> onVideoSelected;
  final ValueChanged<MediaStream> onAudioSelected;

  const QualitySelectorDialog({
    super.key,
    required this.media,
    required this.onVideoSelected,
    required this.onAudioSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      maxChildSize: 0.8,
      minChildSize: 0.3,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.translate('select_quality'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  if (media.videoStreams.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.translate('video')),
                    ...media.videoStreams.map((stream) => _buildStreamTile(
                          context,
                          stream,
                          Icons.video_library,
                          () => onVideoSelected(stream),
                        )),
                  ],
                  if (media.audioStreams.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.translate('audio')),
                    ...media.audioStreams.map((stream) => _buildStreamTile(
                          context,
                          stream,
                          Icons.audiotrack,
                          () => onAudioSelected(stream),
                        )),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildStreamTile(
    BuildContext context,
    MediaStream stream,
    IconData icon,
    VoidCallback onTap,
  ) {
    final quality = stream.formatNote ?? '${stream.height ?? 0}p';
    final size = stream.filesize != null
        ? _formatBytes(stream.filesize!)
        : 'Unknown size';
    final codec = stream.codec ?? stream.ext ?? '';

    return ListTile(
      leading: Icon(icon),
      title: Text(quality),
      subtitle: Text('$codec - $size'),
      trailing: const Icon(Icons.download),
      onTap: onTap,
    );
  }

  String _formatBytes(int bytes) {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }
}
