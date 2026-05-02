import 'package:dio/dio.dart';

import '../../domain/entities/book_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_local_datasource.dart';
import '../datasources/book_remote_datasource.dart';
import '../models/book_model.dart';

/// Implémentation concrète du BookRepository
class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource _remote;
  final BookLocalDataSource _local;
  final Dio _dio;

  /// Cache en mémoire pour éviter les appels répétés
  final Map<int, BookEntity> _bookCache = {};

  BookRepositoryImpl({
    required BookRemoteDataSource remote,
    required BookLocalDataSource local,
    required Dio dio,
  })  : _remote = remote,
        _local = local,
        _dio = dio;

  // ─── Remote ───────────────────────────────────────────────────────────────

  @override
  Future<List<BookEntity>> getBooks({
    int page = 1,
    String? search,
    String? category,
  }) async {
    final response = await _remote.getBooks(page: page, search: search);
    var entities = response.results.map((m) => m.toEntity()).toList();

    // Filtre par catégorie côté client (Gutendex n'a pas ce filtre)
    if (category != null && category != 'Tous') {
      entities = entities.where((b) => b.category == category).toList();
    }

    // Mettre à jour le cache
    for (final book in entities) {
      _bookCache[book.id] = book;
    }

    return entities;
  }

  @override
  Future<BookEntity> getBookById(int id) async {
    if (_bookCache.containsKey(id)) return _bookCache[id]!;

    // Appel direct si pas en cache
    final response = await _remote.getBooks();
    final book = response.results
        .where((b) => b.id == id)
        .map((m) => m.toEntity())
        .firstOrNull;

    if (book == null) throw Exception('Livre introuvable: $id');
    _bookCache[id] = book;
    return book;
  }

  // ─── Local — Progression ──────────────────────────────────────────────────

  @override
  ReadingProgressEntity? getReadingProgress(int bookId) =>
      _local.getReadingProgress(bookId);

  @override
  Future<void> saveReadingProgress(ReadingProgressEntity progress) =>
      _local.saveReadingProgress(progress);

  @override
  List<int> getRecentBookIds() => _local.getRecentBookIds();

  @override
  Future<void> addToRecentHistory(int bookId) =>
      _local.addToRecentHistory(bookId);

  // ─── Local — Téléchargement ───────────────────────────────────────────────

  @override
  Future<String> downloadBook({
    required int bookId,
    required String pdfUrl,
    required void Function(double progress) onProgress,
  }) =>
      _local.downloadBook(
        bookId: bookId,
        pdfUrl: pdfUrl,
        dio: _dio,
        onProgress: onProgress,
      );

  @override
  String? getLocalPdfPath(int bookId) => _local.getLocalPdfPath(bookId);

  @override
  bool isBookDownloaded(int bookId) => _local.isBookDownloaded(bookId);

  @override
  Future<void> deleteDownload(int bookId) => _local.deleteDownload(bookId);

  @override
  List<int> getDownloadedBookIds() => _local.getDownloadedBookIds();
}
