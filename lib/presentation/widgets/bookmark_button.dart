import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_bloc.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_event.dart';

class BookmarkButton extends StatelessWidget {
  final String url;
  final String? title;
  final bool isBookmarked;

  const BookmarkButton({
    super.key,
    required this.url,
    this.title,
    this.isBookmarked = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
        color: isBookmarked
            ? Theme.of(context).colorScheme.primary
            : null,
      ),
      onPressed: () {
        context.read<BookmarkBloc>().add(
              AddBookmarkEvent(url: url, title: title),
            );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bookmark added')),
        );
      },
    );
  }
}
