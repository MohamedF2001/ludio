import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_info.dart';
import '../../../../injection_container.dart';
import '../../data/datasources/book_local_datasource.dart';
import '../../data/datasources/book_remote_datasource.dart';
import '../../data/repositories/book_repository_impl.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/repositories/book_repository.dart';
import '../../domain/usecases/book_usecases.dart';

// ─── Infrastructure Providers ──────────────────────────────────────────────

final bookRemoteDataSourceProvider = Provider<BookRemoteDataSource>(
  (ref) => BookRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final bookLocalDataSourceProvider = Provider<BookLocalDataSource>(
  (ref) => BookLocalDataSourceImpl(dio: ref.watch(dioProvider)),
);

final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => BookRepositoryImpl(
    remote: ref.watch(bookRemoteDataSourceProvider),
    local: ref.watch(bookLocalDataSourceProvider),
    dio: ref.watch(dioProvider),
  ),
);

// ─── Use Case Providers ────────────────────────────────────────────────────

final getBooksUseCaseProvider = Provider(
  (ref) => GetBooksUseCase(ref.watch(bookRepositoryProvider)),
);

final downloadBookUseCaseProvider = Provider(
  (ref) => DownloadBookUseCase(ref.watch(bookRepositoryProvider)),
);

final deleteDownloadUseCaseProvider = Provider(
  (ref) => DeleteDownloadUseCase(ref.watch(bookRepositoryProvider)),
);

// ─── State Notifiers ───────────────────────────────────────────────────────

/// État de la liste de livres avec pagination
class BooksState {
  final List<BookEntity> books;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final bool hasMore;
  final String? activeSearch;
  final String activeCategory;

  const BooksState({
    this.books = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
    this.activeSearch,
    this.activeCategory = 'Tous',
  });

  BooksState copyWith({
    List<BookEntity>? books,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    bool? hasMore,
    String? activeSearch,
    String? activeCategory,
  }) =>
      BooksState(
        books: books ?? this.books,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
        hasMore: hasMore ?? this.hasMore,
        activeSearch: activeSearch ?? this.activeSearch,
        activeCategory: activeCategory ?? this.activeCategory,
      );
}

class BooksNotifier extends StateNotifier<BooksState> {
  final GetBooksUseCase _getBooks;

  BooksNotifier(this._getBooks) : super(const BooksState()) {
    fetch();
  }

  Future<void> fetch({bool reset = false}) async {
    if (reset) {
      state = BooksState(
        activeSearch: state.activeSearch,
        activeCategory: state.activeCategory,
      );
    }

    if (state.isLoading || state.isLoadingMore) return;
    if (!state.hasMore && !reset) return;

    final isFirstPage = state.currentPage == 1 || reset;
    state = state.copyWith(
      isLoading: isFirstPage,
      isLoadingMore: !isFirstPage,
    );

    try {
      final newBooks = await _getBooks(
        page: state.currentPage,
        search: state.activeSearch,
        category: state.activeCategory == 'Tous' ? null : state.activeCategory,
      );

      state = state.copyWith(
        books: isFirstPage ? newBooks : [...state.books, ...newBooks],
        isLoading: false,
        isLoadingMore: false,
        currentPage: state.currentPage + 1,
        hasMore: newBooks.length >= 20,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  Future<void> search(String query) async {
    state = BooksState(activeSearch: query, activeCategory: state.activeCategory);
    await fetch();
  }

  Future<void> filterByCategory(String category) async {
    state = BooksState(activeCategory: category, activeSearch: state.activeSearch);
    await fetch();
  }

  Future<void> refresh() => fetch(reset: true);
}

final booksProvider = StateNotifierProvider<BooksNotifier, BooksState>(
  (ref) => BooksNotifier(ref.watch(getBooksUseCaseProvider)),
);

// ─── Download State ────────────────────────────────────────────────────────

class DownloadState {
  final bool isDownloading;
  final double progress;
  final String? error;
  final bool isDownloaded;

  const DownloadState({
    this.isDownloading = false,
    this.progress = 0,
    this.error,
    this.isDownloaded = false,
  });
}

class DownloadNotifier extends StateNotifier<DownloadState> {
  final DownloadBookUseCase _download;
  final DeleteDownloadUseCase _delete;
  final BookRepository _repository;
  final int bookId;

  DownloadNotifier({
    required DownloadBookUseCase download,
    required DeleteDownloadUseCase delete,
    required BookRepository repository,
    required this.bookId,
  })  : _download = download,
        _delete = delete,
        _repository = repository,
        super(DownloadState(
          isDownloaded: repository.isBookDownloaded(bookId),
        ));

  Future<void> startDownload(String pdfUrl) async {
    state = const DownloadState(isDownloading: true);
    try {
      await _download(
        bookId: bookId,
        pdfUrl: pdfUrl,
        onProgress: (p) => state = DownloadState(isDownloading: true, progress: p),
      );
      state = const DownloadState(isDownloaded: true);
    } catch (e) {
      state = DownloadState(error: e.toString());
    }
  }

  Future<void> deleteDownload() async {
    try {
      await _delete(bookId);
      state = const DownloadState(isDownloaded: false);
    } catch (e) {
      state = DownloadState(error: e.toString());
    }
  }
}

final downloadProvider =
    StateNotifierProvider.family<DownloadNotifier, DownloadState, int>(
  (ref, bookId) => DownloadNotifier(
    download: ref.watch(downloadBookUseCaseProvider),
    delete: ref.watch(deleteDownloadUseCaseProvider),
    repository: ref.watch(bookRepositoryProvider),
    bookId: bookId,
  ),
);

// ─── Reading Progress Provider ─────────────────────────────────────────────

final readingProgressProvider =
    StateNotifierProvider.family<ReadingProgressNotifier, ReadingProgressEntity?, int>(
  (ref, bookId) => ReadingProgressNotifier(
    repository: ref.watch(bookRepositoryProvider),
    bookId: bookId,
  ),
);

class ReadingProgressNotifier
    extends StateNotifier<ReadingProgressEntity?> {
  final BookRepository _repository;
  final int bookId;

  ReadingProgressNotifier({
    required BookRepository repository,
    required this.bookId,
  })  : _repository = repository,
        super(repository.getReadingProgress(bookId));

  Future<void> updateProgress({
    required int currentPage,
    required int totalPages,
  }) async {
    final progress = ReadingProgressEntity(
      bookId: bookId,
      currentPage: currentPage,
      totalPages: totalPages,
      lastReadAt: DateTime.now(),
    );
    await _repository.saveReadingProgress(progress);
    state = progress;
  }
}

// ─── Recent Books ──────────────────────────────────────────────────────────

final recentBookIdsProvider = Provider<List<int>>(
  (ref) => ref.watch(bookRepositoryProvider).getRecentBookIds(),
);

// ─── Downloaded Book IDs ───────────────────────────────────────────────────

final downloadedBookIdsProvider = Provider<List<int>>(
  (ref) => ref.watch(bookRepositoryProvider).getDownloadedBookIds(),
);
