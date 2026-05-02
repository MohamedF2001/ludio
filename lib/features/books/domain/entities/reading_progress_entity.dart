import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading_progress_entity.freezed.dart';

/// Progression de lecture d'un livre
@freezed
class ReadingProgressEntity with _$ReadingProgressEntity {
  const factory ReadingProgressEntity({
    required int bookId,
    required int currentPage,
    required int totalPages,
    required DateTime lastReadAt,
  }) = _ReadingProgressEntity;

  const ReadingProgressEntity._();

  double get percentage =>
      totalPages > 0 ? (currentPage / totalPages).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => percentage >= 0.95;
}
