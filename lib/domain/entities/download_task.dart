class DownloadTask {
  final String id;
  final String url;
  final String? realDownloadUrl;
  final String? title;
  final String? thumbnail;
  final String type;
  final String? quality;
  final int? fileSize;
  final int downloadedBytes;
  final String? filePath;
  final String? fileName;
  final String status;
  final double progress;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isAudioOnly;

  DownloadTask({
    required this.id,
    required this.url,
    this.realDownloadUrl,
    this.title,
    this.thumbnail,
    required this.type,
    this.quality,
    this.fileSize,
    this.downloadedBytes = 0,
    this.filePath,
    this.fileName,
    this.status = 'queued',
    this.progress = 0.0,
    this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
    this.isAudioOnly = false,
  });

  String get formattedFileSize {
    if (fileSize == null || fileSize == 0) return 'Unknown size';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    int i = 0;
    double size = fileSize!.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  String get formattedProgress {
    return '${(progress * 100).toStringAsFixed(1)}%';
  }

  String get formattedDownloadedBytes {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    int i = 0;
    double size = downloadedBytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }
}
