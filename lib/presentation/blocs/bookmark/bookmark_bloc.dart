import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:media_downloader/data/database/database_helper.dart';
import 'package:media_downloader/data/models/bookmark_model.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_event.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_state.dart';

class BookmarkBloc extends Bloc<BookmarkEvent, BookmarkState> {
  final DatabaseHelper databaseHelper;
  final _uuid = const Uuid();

  BookmarkBloc({required this.databaseHelper}) : super(BookmarkLoading()) {
    on<LoadBookmarksEvent>(_onLoadBookmarks);
    on<AddBookmarkEvent>(_onAddBookmark);
    on<RemoveBookmarkEvent>(_onRemoveBookmark);
  }

  Future<void> _onLoadBookmarks(
    LoadBookmarksEvent event,
    Emitter<BookmarkState> emit,
  ) async {
    try {
      emit(BookmarkLoading());
      final bookmarks = await databaseHelper.getAllBookmarks();
      emit(BookmarkLoaded(bookmarks: bookmarks));
    } catch (e) {
      emit(BookmarkError(message: e.toString()));
    }
  }

  Future<void> _onAddBookmark(
    AddBookmarkEvent event,
    Emitter<BookmarkState> emit,
  ) async {
    try {
      final bookmark = BookmarkModel(
        id: _uuid.v4(),
        url: event.url,
        title: event.title,
        favicon: event.favicon,
        createdAt: DateTime.now().toIso8601String(),
      );
      await databaseHelper.insertBookmark(bookmark);
      add(LoadBookmarksEvent());
    } catch (e) {
      emit(BookmarkError(message: e.toString()));
    }
  }

  Future<void> _onRemoveBookmark(
    RemoveBookmarkEvent event,
    Emitter<BookmarkState> emit,
  ) async {
    try {
      await databaseHelper.deleteBookmark(event.id);
      add(LoadBookmarksEvent());
    } catch (e) {
      emit(BookmarkError(message: e.toString()));
    }
  }
}
