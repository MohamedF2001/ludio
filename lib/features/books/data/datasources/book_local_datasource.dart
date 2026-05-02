import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive_storage.dart';
import '../models/book_progress_model.dart';
import '../models/downloaded_book_model.dart';
import '../../domain/entities/reading_progress_entity.dart';

/// Source de données locale — Hive + Fichiers
abstract class BookLocalDataSource {
  ReadingProgressEntity? getReadingProgress(int bookId);
  Future<void> saveReadingProgress(ReadingProgressEntity progress);
  List<int> getRecentBookIds();
  Future<void> addToRecentHistory(int bookId);
  Future<String> downloadBook({
    required int bookId,
    required String pdfUrl,
    required Dio dio,
    required void Function(double) onProgress,
  });
  String? getLocalPdfPath(int bookId);
  bool isBookDownloaded(int bookId);
  Future<void> deleteDownload(int bookId);
  List<int> getDownloadedBookIds();
}

class BookLocalDataSourceImpl implements BookLocalDataSource {
  final Box _progressBox;
  final Box _downloadsBox;
  final Box _historyBox;
  final Dio _dio;

  BookLocalDataSourceImpl({
    required Dio dio,
  })  : _progressBox = HiveStorage.progressBox,
        _downloadsBox = HiveStorage.downloadsBox,
        _historyBox = HiveStorage.historyBox,
        _dio = dio;

  // ─── Progression ──────────────────────────────────────────────────────────

  @override
  ReadingProgressEntity? getReadingProgress(int bookId) {
    try {
      final model = _progressBox.get(bookId.toString()) as BookProgressModel?;
      return model?.toEntity();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveReadingProgress(ReadingProgressEntity progress) async {
    try {
      final model = BookProgressModel.fromEntity(progress);
      await _progressBox.put(progress.bookId.toString(), model);
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'saveReadingProgress');
      throw CacheException(e.toString());
    }
  }

  // ─── Historique ───────────────────────────────────────────────────────────

  @override
  List<int> getRecentBookIds() {
    try {
      final ids = _historyBox.get('recent_ids') as List?;
      return ids?.cast<int>() ?? [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> addToRecentHistory(int bookId) async {
    try {
      final ids = getRecentBookIds();
      ids.remove(bookId);
      ids.insert(0, bookId);
      // Garder max 20 entrées
      final trimmed = ids.take(20).toList();
      await _historyBox.put('recent_ids', trimmed);
    } catch (_) {}
  }

  // ─── Téléchargement ───────────────────────────────────────────────────────

  @override
  Future<String> downloadBook({
    required int bookId,
    required String pdfUrl,
    required Dio dio,
    required void Function(double) onProgress,
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory(
        '${dir.path}/${AppConstants.downloadFolderName}',
      );
      if (!folder.existsSync()) folder.createSync(recursive: true);

      final filePath = '${folder.path}/$bookId.pdf';

      await dio.download(
        pdfUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress(received / total);
        },
      );

      final file = File(filePath);
      final size = await file.length();

      final model = DownloadedBookModel(
        bookId: bookId,
        localPath: filePath,
        downloadedAt: DateTime.now(),
        fileSizeBytes: size,
      );
      await _downloadsBox.put(bookId.toString(), model);

      return filePath;
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'downloadBook');
      throw DownloadException(e.toString());
    }
  }

  @override
  String? getLocalPdfPath(int bookId) {
    try {
      final model =
          _downloadsBox.get(bookId.toString()) as DownloadedBookModel?;
      if (model == null) return null;
      final file = File(model.localPath);
      return file.existsSync() ? model.localPath : null;
    } catch (_) {
      return null;
    }
  }

  @override
  bool isBookDownloaded(int bookId) => getLocalPdfPath(bookId) != null;

  @override
  Future<void> deleteDownload(int bookId) async {
    try {
      final model =
          _downloadsBox.get(bookId.toString()) as DownloadedBookModel?;
      if (model != null) {
        final file = File(model.localPath);
        if (file.existsSync()) file.deleteSync();
        await _downloadsBox.delete(bookId.toString());
      }
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'deleteDownload');
      throw CacheException(e.toString());
    }
  }

  @override
  List<int> getDownloadedBookIds() {
    try {
      return _downloadsBox.keys
          .map((k) => int.tryParse(k.toString()) ?? -1)
          .where((id) => id >= 0)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
