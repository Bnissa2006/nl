import 'package:flutter/material.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/presentation/screens/browser_screen.dart';
import 'package:media_downloader/presentation/screens/downloads_screen.dart';
import 'package:media_downloader/presentation/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    BrowserScreen(),
    DownloadsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.language),
            selectedIcon: const Icon(Icons.language, size: 28),
            label: l10n.translate('browser'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.download),
            selectedIcon: const Icon(Icons.download, size: 28),
            label: l10n.translate('downloads'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            selectedIcon: const Icon(Icons.settings, size: 28),
            label: l10n.translate('settings'),
          ),
        ],
      ),
    );
  }
}
