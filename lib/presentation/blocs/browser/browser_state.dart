import 'package:equatable/equatable.dart';
import 'package:media_downloader/data/models/history_model.dart';

class BrowserTab {
  final String url;
  final String? title;
  final bool canGoBack;
  final bool canGoForward;

  const BrowserTab({
    required this.url,
    this.title,
    this.canGoBack = false,
    this.canGoForward = false,
  });

  BrowserTab copyWith({
    String? url,
    String? title,
    bool? canGoBack,
    bool? canGoForward,
  }) {
    return BrowserTab(
      url: url ?? this.url,
      title: title ?? this.title,
      canGoBack: canGoBack ?? this.canGoBack,
      canGoForward: canGoForward ?? this.canGoForward,
    );
  }
}

abstract class BrowserState extends Equatable {
  const BrowserState();

  @override
  List<Object?> get props => [];
}

class BrowserLoading extends BrowserState {}

class BrowserLoaded extends BrowserState {
  final List<BrowserTab> tabs;
  final int currentTabIndex;
  final List<HistoryModel> history;

  const BrowserLoaded({
    required this.tabs,
    required this.currentTabIndex,
    this.history = const [],
  });

  BrowserTab get currentTab => tabs[currentTabIndex];

  @override
  List<Object?> get props => [tabs, currentTabIndex, history];
}

class BrowserError extends BrowserState {
  final String message;

  const BrowserError({required this.message});

  @override
  List<Object?> get props => [message];
}
