import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/core/theme/theme_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('settings')),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, l10n.translate('theme')),
          BlocBuilder<ThemeCubit, ThemeModeState>(
            builder: (context, state) {
              return Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.translate('system')),
                    value: ThemeMode.system,
                    groupValue: state.themeMode,
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<ThemeCubit>().setTheme(mode);
                      }
                    },
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.translate('light')),
                    value: ThemeMode.light,
                    groupValue: state.themeMode,
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<ThemeCubit>().setTheme(mode);
                      }
                    },
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.translate('dark')),
                    value: ThemeMode.dark,
                    groupValue: state.themeMode,
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<ThemeCubit>().setTheme(mode);
                      }
                    },
                  ),
                ],
              );
            },
          ),
          const Divider(),
          _buildSectionHeader(context, l10n.translate('language')),
          BlocBuilder<LocalizationCubit, LocalizationState>(
            builder: (context, state) {
              return Column(
                children: [
                  RadioListTile<String>(
                    title: Text(l10n.translate('english')),
                    value: 'en',
                    groupValue: state.locale.languageCode,
                    onChanged: (code) {
                      if (code != null) {
                        context
                            .read<LocalizationCubit>()
                            .setLocale(Locale(code));
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.translate('arabic')),
                    value: 'ar',
                    groupValue: state.locale.languageCode,
                    onChanged: (code) {
                      if (code != null) {
                        context
                            .read<LocalizationCubit>()
                            .setLocale(Locale(code));
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.translate('french')),
                    value: 'fr',
                    groupValue: state.locale.languageCode,
                    onChanged: (code) {
                      if (code != null) {
                        context
                            .read<LocalizationCubit>()
                            .setLocale(Locale(code));
                      }
                    },
                  ),
                ],
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Media Downloader'),
            subtitle: const Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
