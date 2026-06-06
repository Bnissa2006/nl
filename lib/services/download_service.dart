import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:media_downloader/data/database/database_helper.dart';
import 'package:media_downloader/data/models/download_task_model.dart';

class DownloadService {
  final DatabaseHelper databaseHelper;
  final Dio _dio;
  final Map<String, CancelToken> _cancelTokens = {};

  DownloadService({required this.databaseHelper})
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(minutes: 30),
          followRedirects: true,
          maxRedirects: 5,
        ));

  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final sdkVersion = int.tryParse(
            Platform.version.split('.').first,
          ) ??
          0;
      if (sdkVersion >= 30) {
        final status = await Permission.manageExternalStorage.request();
        return status.isGranted;
      } else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    return true;
  }

  Future<String> get _downloadDirectory async {
    if (Platform.isAndroid) {
      final dir = Directory('/storage/emulated/0/Download/MediaDownloader');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir.path;
    }
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  Future<void> startDownload({
    required DownloadTaskModel task,
    required void Function(double progress, int received, int total)
        onProgress,
    required void Function() onComplete,
    required void Function(String error) onError,
  }) async {
    final downloadUrl = task.realDownloadUrl ?? task.url;
    final cancelToken = CancelToken();
    _cancelTokens[task.id] = cancelToken;

    try {
      await databaseHelper.updateDownloadStatus(task.id, 'downloading');

      final downloadDir = await _downloadDirectory;
      final fileName = task.fileName ??
          _sanitizeFileName(task.title ?? 'download_${task.id}');
      final extension = task.isAudioOnly == 1 ? '.mp3' : '.mp4';
      final filePath = p.join(downloadDir, '$fileName$extension');

      final file = File(filePath);
      int downloadedBytes = 0;

      if (await file.exists() && task.downloadedBytes > 0) {
        downloadedBytes = task.downloadedBytes;
      }

      final response = await _dio.download(
        downloadUrl,
        filePath,
        cancelToken: cancelToken,
        deleteOnError: false,
        options: Options(
          headers: downloadedBytes > 0
              ? {'Range': 'bytes=$downloadedBytes-'}
              : null,
        ),
        onReceiveProgress: (received, total) {
          final actualReceived = received + downloadedBytes;
          final actualTotal =
              total != -1 ? total + downloadedBytes : task.fileSize ?? -1;
          final progress =
              actualTotal > 0 ? actualReceived / actualTotal : 0.0;

          onProgress(progress, actualReceived, actualTotal);

          databaseHelper.updateDownloadProgress(
            task.id,
            progress,
            actualReceived,
          );
        },
      );

      if (response.statusCode == 200 || response.statusCode == 206) {
        await databaseHelper.updateDownload(
          task.copyWith(
            status: 'completed',
            progress: 1.0,
            filePath: filePath,
            fileName: fileName,
            updatedAt: DateTime.now().toIso8601String(),
          ),
        );
        onComplete();
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return;
      }
      final errorMsg = e.message ?? 'Download failed';
      await databaseHelper.updateDownloadStatus(task.id, 'failed',
          errorMessage: errorMsg);
      onError(errorMsg);
    } catch (e) {
      final errorMsg = e.toString();
      await databaseHelper.updateDownloadStatus(task.id, 'failed',
          errorMessage: errorMsg);
      onError(errorMsg);
    } finally {
      _cancelTokens.remove(task.id);
    }
  }

  Future<void> pauseDownload(String taskId) async {
    final cancelToken = _cancelTokens[taskId];
    if (cancelToken != null && !cancelToken.isCancelled) {
      cancelToken.cancel('paused');
    }
    await databaseHelper.updateDownloadStatus(taskId, 'paused');
  }

  Future<void> cancelDownload(String taskId) async {
    final cancelToken = _cancelTokens[taskId];
    if (cancelToken != null && !cancelToken.isCancelled) {
      cancelToken.cancel('cancelled');
    }
    _cancelTokens.remove(taskId);
    await databaseHelper.updateDownloadStatus(taskId, 'failed',
        errorMessage: 'Cancelled by user');
  }

  Future<void> deleteDownload(String taskId) async {
    await cancelDownload(taskId);
    final task = await databaseHelper.getDownloadById(taskId);
    if (task?.filePath != null) {
      final file = File(task!.filePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    await databaseHelper.deleteDownload(taskId);
  }

  String _sanitizeFileName(String name) {
    return name
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .substring(0, name.length > 100 ? 100 : name.length);
  }
}
