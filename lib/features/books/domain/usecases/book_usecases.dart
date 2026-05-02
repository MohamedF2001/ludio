import '../entities/book_entity.dart';
import '../repositories/book_repository.dart';

/// Récupère une liste paginée de livres
class GetBooksUseCase {
  final BookRepository _repository;
  const GetBooksUseCase(this._repository);

  Future<List<BookEntity>> call({
    int page = 1,
    String? search,
    String? category,
  }) =>
      _repository.getBooks(page: page, search: search, category: category);
}

/// Récupère les détails d'un livre par ID
class GetBookByIdUseCase {
  final BookRepository _repository;
  const GetBookByIdUseCase(this._repository);

  Future<BookEntity> call(int id) => _repository.getBookById(id);
}

/// Télécharge un livre pour la lecture hors-ligne
class DownloadBookUseCase {
  final BookRepository _repository;
  const DownloadBookUseCase(this._repository);

  Future<String> call({
    required int bookId,
    required String pdfUrl,
    required void Function(double progress) onProgress,
  }) =>
      _repository.downloadBook(
        bookId: bookId,
        pdfUrl: pdfUrl,
        onProgress: onProgress,
      );
}

/// Supprime le téléchargement local
class DeleteDownloadUseCase {
  final BookRepository _repository;
  const DeleteDownloadUseCase(this._repository);

  Future<void> call(int bookId) => _repository.deleteDownload(bookId);
}
