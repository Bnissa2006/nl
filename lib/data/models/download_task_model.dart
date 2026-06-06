class DownloadTaskModel {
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
  final String createdAt;
  final String updatedAt;
  final int isAudioOnly;

  DownloadTaskModel({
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
    this.isAudioOnly = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'real_download_url': realDownloadUrl,
      'title': title,
      'thumbnail': thumbnail,
      'type': type,
      'quality': quality,
      'file_size': fileSize,
      'downloaded_bytes': downloadedBytes,
      'file_path': filePath,
      'file_name': fileName,
      'status': status,
      'progress': progress,
      'error_message': errorMessage,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_audio_only': isAudioOnly,
    };
  }

  factory DownloadTaskModel.fromMap(Map<String, dynamic> map) {
    return DownloadTaskModel(
      id: map['id'] as String,
      url: map['url'] as String,
      realDownloadUrl: map['real_download_url'] as String?,
      title: map['title'] as String?,
      thumbnail: map['thumbnail'] as String?,
      type: map['type'] as String,
      quality: map['quality'] as String?,
      fileSize: map['file_size'] as int?,
      downloadedBytes: (map['downloaded_bytes'] as int?) ?? 0,
      filePath: map['file_path'] as String?,
      fileName: map['file_name'] as String?,
      status: (map['status'] as String?) ?? 'queued',
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      errorMessage: map['error_message'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      isAudioOnly: (map['is_audio_only'] as int?) ?? 0,
    );
  }

  DownloadTaskModel copyWith({
    String? id,
    String? url,
    String? realDownloadUrl,
    String? title,
    String? thumbnail,
    String? type,
    String? quality,
    int? fileSize,
    int? downloadedBytes,
    String? filePath,
    String? fileName,
    String? status,
    double? progress,
    String? errorMessage,
    String? createdAt,
    String? updatedAt,
    int? isAudioOnly,
  }) {
    return DownloadTaskModel(
      id: id ?? this.id,
      url: url ?? this.url,
      realDownloadUrl: realDownloadUrl ?? this.realDownloadUrl,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      type: type ?? this.type,
      quality: quality ?? this.quality,
      fileSize: fileSize ?? this.fileSize,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isAudioOnly: isAudioOnly ?? this.isAudioOnly,
    );
  }
}
