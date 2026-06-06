import 'package:equatable/equatable.dart';
import 'package:media_downloader/data/models/bookmark_model.dart';

abstract class BookmarkState extends Equatable {
  const BookmarkState();

  @override
  List<Object?> get props => [];
}

class BookmarkLoading extends BookmarkState {}

class BookmarkLoaded extends BookmarkState {
  final List<BookmarkModel> bookmarks;

  const BookmarkLoaded({required this.bookmarks});

  @override
  List<Object?> get props => [bookmarks];
}

class BookmarkError extends BookmarkState {
  final String message;

  const BookmarkError({required this.message});

  @override
  List<Object?> get props => [message];
}
