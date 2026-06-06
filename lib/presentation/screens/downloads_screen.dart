import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/blocs/download/download_bloc.dart';
import 'package:media_downloader/presentation/blocs/download/download_event.dart';
import 'package:media_downloader/presentation/blocs/download/download_state.dart';
import 'package:media_downloader/presentation/widgets/download_list_item.dart';
import 'package:media_downloader/presentation/widgets/empty_state_widget.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('downloads')),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_completed') {
                final state = context.read<DownloadBloc>().state;
                if (state is DownloadLoaded) {
                  for (final task in state.downloads) {
                    if (task.status == 'completed') {
                      context
                          .read<DownloadBloc>()
                          .add(DeleteDownloadEvent(taskId: task.id));
                    }
                  }
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'clear_completed',
                child: Text(l10n.translate('clear_all')),
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<DownloadBloc, DownloadState>(
        builder: (context, state) {
          if (state is DownloadLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DownloadError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<DownloadBloc>().add(LoadDownloadsEvent()),
                    child: Text(l10n.translate('retry')),
                  ),
                ],
              ),
            );
          }
          if (state is DownloadLoaded) {
            if (state.downloads.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.download_outlined,
                message: l10n.translate('no_downloads'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.downloads.length,
              itemBuilder: (context, index) {
                return DownloadListItem(task: state.downloads[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
