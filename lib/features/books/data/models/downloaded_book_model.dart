import 'package:hive/hive.dart';

part 'downloaded_book_model.g.dart';

/// Modèle Hive pour référencer les livres téléchargés
@HiveType(typeId: 1)
class DownloadedBookModel extends HiveObject {
  @HiveField(0)
  int bookId;

  @HiveField(1)
  String localPath;

  @HiveField(2)
  DateTime downloadedAt;

  @HiveField(3)
  int fileSizeBytes;

  DownloadedBookModel({
    required this.bookId,
    required this.localPath,
    required this.downloadedAt,
    required this.fileSizeBytes,
  });
}
