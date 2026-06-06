import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_downloader/app.dart';
import 'package:media_downloader/core/theme/theme_cubit.dart';
import 'package:media_downloader/core/localization/app_localizations.dart';
import 'package:media_downloader/data/database/database_helper.dart';
import 'package:media_downloader/presentation/blocs/download/download_bloc.dart';
import 'package:media_downloader/presentation/blocs/browser/browser_bloc.dart';
import 'package:media_downloader/presentation/blocs/media_detection/media_detection_bloc.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_bloc.dart';
import 'package:media_downloader/presentation/blocs/bookmark/bookmark_event.dart';
import 'package:media_downloader/presentation/blocs/download/download_event.dart';
import 'package:media_downloader/presentation/blocs/player/player_bloc.dart';
import 'package:media_downloader/services/download_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databaseHelper = DatabaseHelper();
  await databaseHelper.database;
  final downloadService = DownloadService(databaseHelper: databaseHelper);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        BlocProvider<LocalizationCubit>(create: (_) => LocalizationCubit()),
        BlocProvider<DownloadBloc>(
          create: (_) => DownloadBloc(
            downloadService: downloadService,
            databaseHelper: databaseHelper,
          )..add(LoadDownloadsEvent()),
        ),
        BlocProvider<BrowserBloc>(
          create: (_) => BrowserBloc(databaseHelper: databaseHelper),
        ),
        BlocProvider<MediaDetectionBloc>(
          create: (_) => MediaDetectionBloc(),
        ),
        BlocProvider<BookmarkBloc>(
          create: (_) => BookmarkBloc(databaseHelper: databaseHelper)
            ..add(LoadBookmarksEvent()),
        ),
        BlocProvider<PlayerBloc>(create: (_) => PlayerBloc()),
      ],
      child: const MediaDownloaderApp(),
    ),
  );
}
