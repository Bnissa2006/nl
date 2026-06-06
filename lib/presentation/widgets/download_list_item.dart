import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/data/models/download_task_model.dart';
import 'package:media_downloader/presentation/blocs/download/download_bloc.dart';
import 'package:media_downloader/presentation/blocs/download/download_event.dart';
import 'package:media_downloader/presentation/screens/player_screen.dart';
import 'package:media_downloader/presentation/widgets/progress_indicator_widget.dart';

class DownloadListItem extends StatelessWidget {
  final DownloadTaskModel task;

  const DownloadListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.translate('confirm_delete')),
            content: Text(l10n.translate('are_you_sure')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.translate('no')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.translate('yes')),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        context.read<DownloadBloc>().add(DeleteDownloadEvent(taskId: task.id));
      },
      child: Card(
        child: InkWell(
          onTap: task.status == 'completed' && task.filePath != null
              ? () => _openPlayer(context)
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildThumbnail(),
                const SizedBox(width: 12),
                Expanded(child: _buildInfo(context, l10n)),
                _buildActions(context, l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 60,
        height: 60,
        child: task.thumbnail != null
            ? CachedNetworkImage(
                imageUrl: task.thumbnail!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _defaultIcon(),
                errorWidget: (_, __, ___) => _defaultIcon(),
              )
            : _defaultIcon(),
      ),
    );
  }

  Widget _defaultIcon() {
    return Container(
      color: Colors.grey[300],
      child: Icon(
        task.type == 'audio' ? Icons.audiotrack : Icons.video_library,
        color: Colors.grey[600],
      ),
    );
  }

  Widget _buildInfo(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title ?? 'Untitled',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _buildStatusChip(context, l10n),
            if (task.quality != null) ...[
              const SizedBox(width: 6),
              Text(
                task.quality!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        if (task.status == 'downloading') ...[
          const SizedBox(height: 6),
          ProgressIndicatorWidget(
            progress: task.progress,
            downloadedBytes: task.downloadedBytes,
            totalBytes: task.fileSize ?? 0,
          ),
        ],
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, AppLocalizations l10n) {
    Color color;
    String label;
    switch (task.status) {
      case 'downloading':
        color = Colors.blue;
        label = l10n.translate('downloading');
        break;
      case 'completed':
        color = Colors.green;
        label = l10n.translate('completed');
        break;
      case 'failed':
        color = Colors.red;
        label = l10n.translate('failed');
        break;
      case 'paused':
        color = Colors.orange;
        label = l10n.translate('paused');
        break;
      default:
        color = Colors.grey;
        label = l10n.translate('queued');
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildActions(BuildContext context, AppLocalizations l10n) {
    switch (task.status) {
      case 'downloading':
        return IconButton(
          icon: const Icon(Icons.pause_circle_outline),
          onPressed: () => context
              .read<DownloadBloc>()
              .add(PauseDownloadEvent(taskId: task.id)),
        );
      case 'paused':
        return IconButton(
          icon: const Icon(Icons.play_circle_outline),
          onPressed: () => context
              .read<DownloadBloc>()
              .add(ResumeDownloadEvent(taskId: task.id)),
        );
      case 'failed':
        return IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => context
              .read<DownloadBloc>()
              .add(RetryDownloadEvent(taskId: task.id)),
        );
      case 'completed':
        return const Icon(Icons.check_circle, color: Colors.green);
      default:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
    }
  }

  void _openPlayer(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          filePath: task.filePath!,
          title: task.title,
        ),
      ),
    );
  }
}
