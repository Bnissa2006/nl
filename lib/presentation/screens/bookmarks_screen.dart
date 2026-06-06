import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_bloc.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_event.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_state.dart';
import 'package:media_downloader/presentation/widgets/empty_state_widget.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('bookmarks')),
      ),
      body: BlocBuilder<BookmarkBloc, BookmarkState>(
        builder: (context, state) {
          if (state is BookmarkLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is BookmarkError) {
            return Center(child: Text(state.message));
          }
          if (state is BookmarkLoaded) {
            if (state.bookmarks.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.bookmark_outline,
                message: l10n.translate('no_bookmarks'),
              );
            }
            return ListView.builder(
              itemCount: state.bookmarks.length,
              itemBuilder: (context, index) {
                final bookmark = state.bookmarks[index];
                return Dismissible(
                  key: Key(bookmark.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child:
                        const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context
                        .read<BookmarkBloc>()
                        .add(RemoveBookmarkEvent(id: bookmark.id));
                  },
                  child: ListTile(
                    leading: const Icon(Icons.bookmark),
                    title: Text(
                      bookmark.title ?? bookmark.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      bookmark.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => Navigator.pop(context, bookmark.url),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
