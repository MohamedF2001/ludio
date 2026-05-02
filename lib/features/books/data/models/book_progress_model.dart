import 'package:hive/hive.dart';

import '../../domain/entities/reading_progress_entity.dart';

part 'book_progress_model.g.dart';

/// Modèle Hive pour sauvegarder la progression de lecture
@HiveType(typeId: 0)
class BookProgressModel extends HiveObject {
  @HiveField(0)
  int bookId;

  @HiveField(1)
  int currentPage;

  @HiveField(2)
  int totalPages;

  @HiveField(3)
  DateTime lastReadAt;

  BookProgressModel({
    required this.bookId,
    required this.currentPage,
    required this.totalPages,
    required this.lastReadAt,
  });

  ReadingProgressEntity toEntity() => ReadingProgressEntity(
        bookId: bookId,
        currentPage: currentPage,
        totalPages: totalPages,
        lastReadAt: lastReadAt,
      );

  static BookProgressModel fromEntity(ReadingProgressEntity entity) =>
      BookProgressModel(
        bookId: entity.bookId,
        currentPage: entity.currentPage,
        totalPages: entity.totalPages,
        lastReadAt: entity.lastReadAt,
      );
}
