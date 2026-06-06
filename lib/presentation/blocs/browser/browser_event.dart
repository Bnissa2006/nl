import 'package:equatable/equatable.dart';

abstract class BrowserEvent extends Equatable {
  const BrowserEvent();

  @override
  List<Object?> get props => [];
}

class NavigateToUrlEvent extends BrowserEvent {
  final String url;

  const NavigateToUrlEvent({required this.url});

  @override
  List<Object?> get props => [url];
}

class UpdateCurrentUrlEvent extends BrowserEvent {
  final String url;
  final String? title;

  const UpdateCurrentUrlEvent({required this.url, this.title});

  @override
  List<Object?> get props => [url, title];
}

class GoBackEvent extends BrowserEvent {}

class GoForwardEvent extends BrowserEvent {}

class RefreshPageEvent extends BrowserEvent {}

class GoHomeEvent extends BrowserEvent {}

class AddTabEvent extends BrowserEvent {}

class CloseTabEvent extends BrowserEvent {
  final int index;

  const CloseTabEvent({required this.index});

  @override
  List<Object?> get props => [index];
}

class SwitchTabEvent extends BrowserEvent {
  final int index;

  const SwitchTabEvent({required this.index});

  @override
  List<Object?> get props => [index];
}

class LoadHistoryEvent extends BrowserEvent {}
