# Media Downloader

A production-grade Android media downloader application built with Flutter, similar to SnapTube. Features an embedded browser with media detection, multi-format downloads with real progress tracking, and a local media player.

## Architecture

- **Clean Architecture** with **MVVM** pattern
- **State Management**: flutter_bloc
- **Database**: SQLite (sqflite)
- **Networking**: Dio with real stream downloads
- **Media Extraction**: flutter_ytdlp_plugin (Chaquopy + yt-dlp)

## Features

- **Embedded Browser**: Multi-tab support, navigation stack, history & bookmarks
- **Media Detection**: Automatic video/audio stream extraction from YouTube, Vimeo, Dailymotion, etc.
- **Download Manager**: Pause/Resume/Cancel/Retry with real progress tracking via HTTP Range headers
- **Local Player**: video_player + chewie with speed controls (0.5x - 2x)
- **Trilingual**: Arabic, English, French with instant switching
- **Themes**: Light, Dark, System with Material Design 3

## Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/ (app_theme.dart, theme_cubit.dart)
│   └── localization/ (app_localizations.dart)
├── data/
│   ├── database/ (database_helper.dart)
│   └── models/ (download_task_model.dart, bookmark_model.dart, history_model.dart)
├── domain/
│   └── entities/ (download_task.dart)
├── presentation/
│   ├── blocs/ (download, browser, media_detection, bookmark, player)
│   ├── screens/ (home, browser, downloads, player, settings, bookmarks, history)
│   └── widgets/ (address_bar, download_list_item, quality_selector_dialog, etc.)
└── services/
    └── download_service.dart
```

## Setup

```bash
flutter pub get
flutter run
```

## Android Requirements

- minSdkVersion: 21
- Target: Android (Material Design 3)
- Chaquopy Python 3.8 for yt-dlp integration
- Core library desugaring enabled

## Permissions

- INTERNET, NETWORK_STATE, WIFI_STATE
- READ/WRITE/MANAGE_EXTERNAL_STORAGE
- FOREGROUND_SERVICE, FOREGROUND_SERVICE_DATA_SYNC
- POST_NOTIFICATIONS
