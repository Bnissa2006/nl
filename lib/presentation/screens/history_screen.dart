import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_bloc.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_event.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_state.dart';
import 'package:media_downloader/presentation/widgets/empty_state_widget.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BrowserBloc>().add(LoadHistoryEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('history')),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => _showClearConfirmation(context, l10n),
          ),
        ],
      ),
      body: BlocBuilder<BrowserBloc, BrowserState>(
        builder: (context, state) {
          if (state is BrowserLoaded) {
            if (state.history.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.history,
                message: l10n.translate('no_history'),
              );
            }
            return ListView.builder(
              itemCount: state.history.length,
              itemBuilder: (context, index) {
                final item = state.history[index];
                return ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(
                    item.title ?? item.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.pop(context, item.url),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _showClearConfirmation(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.translate('clear_history')),
        content: Text(l10n.translate('are_you_sure')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.translate('no')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<BrowserBloc>().add(LoadHistoryEvent());
            },
            child: Text(l10n.translate('yes')),
          ),
        ],
      ),
    );
  }
}
