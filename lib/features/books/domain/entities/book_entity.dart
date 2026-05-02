/*
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_entity.freezed.dart';

/// Entité domaine représentant un livre
@freezed
class BookEntity with _$BookEntity {
  const factory BookEntity({
    required int id,
    required String title,
    required List<String> authors,
    required List<String> subjects,
    required List<String> languages,
    required int downloadCount,
    required Map<String, String> formats,
    required String category,
    @Default('Text') String mediaType,
  }) = _BookEntity;

  const BookEntity._();

  // ─── Computed properties ──────────────────────────────────────────────────

  String get authorDisplay =>
      authors.isNotEmpty ? authors.join(', ') : 'Auteur inconnu';

  String? get coverImageUrl {
    return formats['image/jpeg'] ??
        formats['image/png'] ??
        formats['image/jpg'];
  }

  String? get pdfUrl {
    // Priorité : PDF sans images > PDF complet
    return formats['application/pdf'] ??
        formats['application/x-pdf'];
  }

  String? get textUrl =>
      formats['text/plain; charset=utf-8'] ??
      formats['text/plain'];

  bool get hasPdf => pdfUrl != null;

  bool get hasText => textUrl != null;
}
*/

import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_entity.freezed.dart';

/// Entité domaine représentant un livre
@freezed
class BookEntity with _$BookEntity {
  const factory BookEntity({
    required int id,
    required String title,
    required List<String> authors,
    required List<String> subjects,
    required List<String> languages,
    required int downloadCount,
    required Map<String, String> formats,
    required String category,
    @Default('Text') String mediaType,
  }) = _BookEntity;

  const BookEntity._();

  // ─── Computed properties ────────────────────────────────────────────────

  String get authorDisplay =>
      authors.isNotEmpty ? authors.join(', ') : 'Auteur inconnu';

  String? get coverImageUrl {
    return formats['image/jpeg'] ??
        formats['image/png'] ??
        formats['image/jpg'];
  }

  String? get pdfUrl {
    return formats['application/pdf'] ??
        formats['application/x-pdf'];
  }

  String? get textUrl {
    return formats['text/plain; charset=utf-8'] ??
        formats['text/plain'];
  }

  String? get audioUrl {
    return formats['audio/mpeg'] ??
        formats['audio/mp4'] ??
        formats['audio/ogg'];
  }

  bool get hasPdf => pdfUrl != null;

  bool get hasText => textUrl != null;

  bool get isAudioBook => mediaType == 'Sound' || audioUrl != null;
}

