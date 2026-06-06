import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_bloc.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_event.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_state.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_bloc.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_event.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_state.dart';
import 'package:media_downloader/presentation/widgets/address_bar.dart';
import 'package:media_downloader/presentation/widgets/download_floating_button.dart';
import 'package:media_downloader/presentation/screens/bookmarks_screen.dart';
import 'package:media_downloader/presentation/screens/history_screen.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  InAppWebViewController? _webViewController;
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  String _processInput(String input) {
    if (input.startsWith('http://') || input.startsWith('https://')) {
      return input;
    }
    if (input.contains('.') && !input.contains(' ')) {
      return 'https://$input';
    }
    return 'https://www.google.com/search?q=${Uri.encodeComponent(input)}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrowserBloc, BrowserState>(
      builder: (context, browserState) {
        if (browserState is! BrowserLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: SafeArea(
              child: AddressBar(
                controller: _urlController,
                isLoading: _isLoading,
                onSubmitted: (value) {
                  final url = _processInput(value.trim());
                  _webViewController?.loadUrl(
                    urlRequest: URLRequest(url: WebUri(url)),
                  );
                  context
                      .read<BrowserBloc>()
                      .add(NavigateToUrlEvent(url: url));
                },
                onRefresh: () => _webViewController?.reload(),
              ),
            ),
          ),
          body: Column(
            children: [
              if (_isLoading) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: InAppWebView(
                  initialUrlRequest: URLRequest(
                    url: WebUri(browserState.currentTab.url),
                  ),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                    useHybridComposition: true,
                  ),
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                  },
                  onLoadStart: (controller, url) {
                    setState(() => _isLoading = true);
                    if (url != null) {
                      _urlController.text = url.toString();
                    }
                  },
                  onLoadStop: (controller, url) async {
                    setState(() => _isLoading = false);
                    if (url != null) {
                      final title = await controller.getTitle();
                      _urlController.text = url.toString();
                      if (context.mounted) {
                        context.read<BrowserBloc>().add(
                              UpdateCurrentUrlEvent(
                                url: url.toString(),
                                title: title,
                              ),
                            );
                        context.read<MediaDetectionBloc>().add(
                              DetectMediaEvent(url: url.toString()),
                            );
                      }
                    }
                  },
                  onProgressChanged: (controller, progress) {
                    if (progress == 100) {
                      setState(() => _isLoading = false);
                    }
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildBrowserToolbar(context, browserState),
          floatingActionButton: BlocBuilder<MediaDetectionBloc,
              MediaDetectionState>(
            builder: (context, mediaState) {
              if (mediaState is MediaDetectionLoaded) {
                return DownloadFloatingButton(
                  media: mediaState.media,
                  sourceUrl: browserState.currentTab.url,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }

  Widget _buildBrowserToolbar(BuildContext context, BrowserLoaded state) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            onPressed: () => _webViewController?.goBack(),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 20),
            onPressed: () => _webViewController?.goForward(),
          ),
          IconButton(
            icon: const Icon(Icons.home, size: 20),
            onPressed: () {
              _webViewController?.loadUrl(
                urlRequest:
                    URLRequest(url: WebUri('https://www.google.com')),
              );
              context.read<BrowserBloc>().add(GoHomeEvent());
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookmarksScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.tab, size: 20),
            onPressed: () => _showTabSwitcher(context, state),
          ),
        ],
      ),
    );
  }

  void _showTabSwitcher(BuildContext context, BrowserLoaded state) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Tabs'),
              trailing: IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  context.read<BrowserBloc>().add(AddTabEvent());
                  Navigator.pop(ctx);
                },
              ),
            ),
            ...List.generate(state.tabs.length, (index) {
              final tab = state.tabs[index];
              return ListTile(
                selected: index == state.currentTabIndex,
                title: Text(
                  tab.title ?? tab.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  tab.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: state.tabs.length > 1
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          context
                              .read<BrowserBloc>()
                              .add(CloseTabEvent(index: index));
                          Navigator.pop(ctx);
                        },
                      )
                    : null,
                onTap: () {
                  context
                      .read<BrowserBloc>()
                      .add(SwitchTabEvent(index: index));
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        );
      },
    );
  }
}
