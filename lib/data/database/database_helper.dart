import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:media_downloader/data/models/download_task_model.dart';
import 'package:media_downloader/data/models/bookmark_model.dart';
import 'package:media_downloader/data/models/history_model.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'media_downloader.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE downloads (
        id TEXT PRIMARY KEY,
        url TEXT NOT NULL,
        real_download_url TEXT,
        title TEXT,
        thumbnail TEXT,
        type TEXT NOT NULL,
        quality TEXT,
        file_size INTEGER,
        downloaded_bytes INTEGER DEFAULT 0,
        file_path TEXT,
        file_name TEXT,
        status TEXT DEFAULT 'queued',
        progress REAL DEFAULT 0.0,
        error_message TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_audio_only INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks (
        id TEXT PRIMARY KEY,
        url TEXT NOT NULL,
        title TEXT,
        favicon TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE history (
        id TEXT PRIMARY KEY,
        url TEXT NOT NULL,
        title TEXT,
        visited_at TEXT NOT NULL,
        favicon TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  // Downloads CRUD
  Future<int> insertDownload(DownloadTaskModel task) async {
    final db = await database;
    return await db.insert(
      'downloads',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateDownload(DownloadTaskModel task) async {
    final db = await database;
    return await db.update(
      'downloads',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteDownload(String id) async {
    final db = await database;
    return await db.delete('downloads', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<DownloadTaskModel>> getAllDownloads() async {
    final db = await database;
    final maps = await db.query('downloads', orderBy: 'created_at DESC');
    return maps.map((map) => DownloadTaskModel.fromMap(map)).toList();
  }

  Future<DownloadTaskModel?> getDownloadById(String id) async {
    final db = await database;
    final maps = await db.query('downloads', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return DownloadTaskModel.fromMap(maps.first);
  }

  Future<int> updateDownloadProgress(
    String id,
    double progress,
    int downloadedBytes,
  ) async {
    final db = await database;
    return await db.update(
      'downloads',
      {
        'progress': progress,
        'downloaded_bytes': downloadedBytes,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateDownloadStatus(String id, String status,
      {String? errorMessage}) async {
    final db = await database;
    final Map<String, dynamic> values = {
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (errorMessage != null) {
      values['error_message'] = errorMessage;
    }
    return await db.update('downloads', values,
        where: 'id = ?', whereArgs: [id]);
  }

  // Bookmarks CRUD
  Future<int> insertBookmark(BookmarkModel bookmark) async {
    final db = await database;
    return await db.insert(
      'bookmarks',
      bookmark.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteBookmark(String id) async {
    final db = await database;
    return await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<BookmarkModel>> getAllBookmarks() async {
    final db = await database;
    final maps = await db.query('bookmarks', orderBy: 'created_at DESC');
    return maps.map((map) => BookmarkModel.fromMap(map)).toList();
  }

  Future<bool> isBookmarked(String url) async {
    final db = await database;
    final result =
        await db.query('bookmarks', where: 'url = ?', whereArgs: [url]);
    return result.isNotEmpty;
  }

  // History CRUD
  Future<int> insertHistory(HistoryModel history) async {
    final db = await database;
    return await db.insert(
      'history',
      history.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteHistoryItem(String id) async {
    final db = await database;
    return await db.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearHistory() async {
    final db = await database;
    return await db.delete('history');
  }

  Future<List<HistoryModel>> getAllHistory() async {
    final db = await database;
    final maps = await db.query('history', orderBy: 'visited_at DESC');
    return maps.map((map) => HistoryModel.fromMap(map)).toList();
  }

  // Settings
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps =
        await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }
}
