import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_bloc.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_event.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_state.dart';

class TabSwitcherWidget extends StatelessWidget {
  const TabSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrowserBloc, BrowserState>(
      builder: (context, state) {
        if (state is! BrowserLoaded) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tabs (${state.tabs.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () =>
                        context.read<BrowserBloc>().add(AddTabEvent()),
                  ),
                ],
              ),
              const Divider(),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.tabs.length,
                  itemBuilder: (context, index) {
                    final tab = state.tabs[index];
                    final isActive = index == state.currentTabIndex;
                    return ListTile(
                      selected: isActive,
                      leading: Icon(
                        Icons.tab,
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(
                        tab.title ?? 'New Tab',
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
                              onPressed: () => context
                                  .read<BrowserBloc>()
                                  .add(CloseTabEvent(index: index)),
                            )
                          : null,
                      onTap: () => context
                          .read<BrowserBloc>()
                          .add(SwitchTabEvent(index: index)),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
