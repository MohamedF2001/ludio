import '../entities/book_entity.dart';
import '../entities/reading_progress_entity.dart';

/// Contrat du repository livres (domaine)
abstract class BookRepository {
  /// Récupère une page de livres français
  Future<List<BookEntity>> getBooks({
    int page = 1,
    String? search,
    String? category,
  });

  /// Récupère les détails d'un livre
  Future<BookEntity> getBookById(int id);

  /// Récupère la progression de lecture sauvegardée
  ReadingProgressEntity? getReadingProgress(int bookId);

  /// Sauvegarde la progression de lecture
  Future<void> saveReadingProgress(ReadingProgressEntity progress);

  /// Retourne les livres récemment consultés
  List<int> getRecentBookIds();

  /// Ajoute un livre à l'historique récent
  Future<void> addToRecentHistory(int bookId);

  /// Télécharge le PDF d'un livre localement
  Future<String> downloadBook({
    required int bookId,
    required String pdfUrl,
    required void Function(double progress) onProgress,
  });

  /// Retourne le chemin local du PDF si téléchargé
  String? getLocalPdfPath(int bookId);

  /// Vérifie si un livre est téléchargé
  bool isBookDownloaded(int bookId);

  /// Supprime le fichier local
  Future<void> deleteDownload(int bookId);

  /// Liste les IDs de livres téléchargés
  List<int> getDownloadedBookIds();
}
