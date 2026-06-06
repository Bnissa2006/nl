import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:media_downloader/data/database/database_helper.dart';
import 'package:media_downloader/data/models/history_model.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_event.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_state.dart';

class BrowserBloc extends Bloc<BrowserEvent, BrowserState> {
  final DatabaseHelper databaseHelper;
  final _uuid = const Uuid();

  static const String _homeUrl = 'https://www.google.com';

  BrowserBloc({required this.databaseHelper})
      : super(BrowserLoaded(
          tabs: const [BrowserTab(url: 'https://www.google.com')],
          currentTabIndex: 0,
        )) {
    on<NavigateToUrlEvent>(_onNavigateToUrl);
    on<UpdateCurrentUrlEvent>(_onUpdateCurrentUrl);
    on<GoBackEvent>(_onGoBack);
    on<GoForwardEvent>(_onGoForward);
    on<RefreshPageEvent>(_onRefresh);
    on<GoHomeEvent>(_onGoHome);
    on<AddTabEvent>(_onAddTab);
    on<CloseTabEvent>(_onCloseTab);
    on<SwitchTabEvent>(_onSwitchTab);
    on<LoadHistoryEvent>(_onLoadHistory);
  }

  Future<void> _onNavigateToUrl(
    NavigateToUrlEvent event,
    Emitter<BrowserState> emit,
  ) async {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      final tabs = List<BrowserTab>.from(currentState.tabs);
      tabs[currentState.currentTabIndex] = tabs[currentState.currentTabIndex]
          .copyWith(url: event.url);
      emit(BrowserLoaded(
        tabs: tabs,
        currentTabIndex: currentState.currentTabIndex,
        history: currentState.history,
      ));
    }
  }

  Future<void> _onUpdateCurrentUrl(
    UpdateCurrentUrlEvent event,
    Emitter<BrowserState> emit,
  ) async {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      final tabs = List<BrowserTab>.from(currentState.tabs);
      tabs[currentState.currentTabIndex] = tabs[currentState.currentTabIndex]
          .copyWith(url: event.url, title: event.title);

      try {
        await databaseHelper.insertHistory(HistoryModel(
          id: _uuid.v4(),
          url: event.url,
          title: event.title,
          visitedAt: DateTime.now().toIso8601String(),
        ));
      } catch (_) {}

      emit(BrowserLoaded(
        tabs: tabs,
        currentTabIndex: currentState.currentTabIndex,
        history: currentState.history,
      ));
    }
  }

  void _onGoBack(GoBackEvent event, Emitter<BrowserState> emit) {}

  void _onGoForward(GoForwardEvent event, Emitter<BrowserState> emit) {}

  void _onRefresh(RefreshPageEvent event, Emitter<BrowserState> emit) {}

  void _onGoHome(GoHomeEvent event, Emitter<BrowserState> emit) {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      final tabs = List<BrowserTab>.from(currentState.tabs);
      tabs[currentState.currentTabIndex] =
          tabs[currentState.currentTabIndex].copyWith(url: _homeUrl);
      emit(BrowserLoaded(
        tabs: tabs,
        currentTabIndex: currentState.currentTabIndex,
        history: currentState.history,
      ));
    }
  }

  void _onAddTab(AddTabEvent event, Emitter<BrowserState> emit) {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      final tabs = List<BrowserTab>.from(currentState.tabs);
      tabs.add(const BrowserTab(url: 'https://www.google.com'));
      emit(BrowserLoaded(
        tabs: tabs,
        currentTabIndex: tabs.length - 1,
        history: currentState.history,
      ));
    }
  }

  void _onCloseTab(CloseTabEvent event, Emitter<BrowserState> emit) {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      if (currentState.tabs.length <= 1) return;
      final tabs = List<BrowserTab>.from(currentState.tabs);
      tabs.removeAt(event.index);
      final newIndex = event.index >= tabs.length ? tabs.length - 1 : event.index;
      emit(BrowserLoaded(
        tabs: tabs,
        currentTabIndex: newIndex,
        history: currentState.history,
      ));
    }
  }

  void _onSwitchTab(SwitchTabEvent event, Emitter<BrowserState> emit) {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      emit(BrowserLoaded(
        tabs: currentState.tabs,
        currentTabIndex: event.index,
        history: currentState.history,
      ));
    }
  }

  Future<void> _onLoadHistory(
    LoadHistoryEvent event,
    Emitter<BrowserState> emit,
  ) async {
    if (state is BrowserLoaded) {
      final currentState = state as BrowserLoaded;
      try {
        final history = await databaseHelper.getAllHistory();
        emit(BrowserLoaded(
          tabs: currentState.tabs,
          currentTabIndex: currentState.currentTabIndex,
          history: history,
        ));
      } catch (e) {
        emit(BrowserError(message: e.toString()));
      }
    }
  }
}
