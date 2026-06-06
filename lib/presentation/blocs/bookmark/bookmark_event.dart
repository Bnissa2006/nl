import 'package:equatable/equatable.dart';

abstract class BookmarkEvent extends Equatable {
  const BookmarkEvent();

  @override
  List<Object?> get props => [];
}

class LoadBookmarksEvent extends BookmarkEvent {}

class AddBookmarkEvent extends BookmarkEvent {
  final String url;
  final String? title;
  final String? favicon;

  const AddBookmarkEvent({required this.url, this.title, this.favicon});

  @override
  List<Object?> get props => [url, title, favicon];
}

class RemoveBookmarkEvent extends BookmarkEvent {
  final String id;

  const RemoveBookmarkEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
