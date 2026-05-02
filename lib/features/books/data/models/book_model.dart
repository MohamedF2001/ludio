import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/book_entity.dart';
import '../../../../core/utils/category_mapper.dart';

part 'book_model.freezed.dart';
part 'book_model.g.dart';

@freezed
class BookModel with _$BookModel {
  const factory BookModel({
    required int id,
    required String title,
    @Default([]) List<PersonModel> authors,
    @Default([]) List<String> subjects,
    @Default([]) List<String> languages,
    @JsonKey(name: 'download_count') @Default(0) int downloadCount,
    @Default({}) Map<String, String> formats,
    @JsonKey(name: 'media_type') @Default('Text') String mediaType,
  }) = _BookModel;

  factory BookModel.fromJson(Map<String, dynamic> json) =>
      _$BookModelFromJson(json);
}

@freezed
class PersonModel with _$PersonModel {
  const factory PersonModel({
    required String name,
    @JsonKey(name: 'birth_year') int? birthYear,
    @JsonKey(name: 'death_year') int? deathYear,
  }) = _PersonModel;

  factory PersonModel.fromJson(Map<String, dynamic> json) =>
      _$PersonModelFromJson(json);
}

@freezed
class GutendexResponseModel with _$GutendexResponseModel {
  const factory GutendexResponseModel({
    required int count,
    String? next,
    String? previous,
    required List<BookModel> results,
  }) = _GutendexResponseModel;

  factory GutendexResponseModel.fromJson(Map<String, dynamic> json) =>
      _$GutendexResponseModelFromJson(json);
}

/// Extension de conversion Model → Entity
extension BookModelMapper on BookModel {
  BookEntity toEntity() => BookEntity(
        id: id,
        title: title,
        authors: authors.map((a) => a.name).toList(),
        subjects: subjects,
        languages: languages,
        downloadCount: downloadCount,
        formats: formats,
        category: mediaType == 'Sound'
            ? 'Audio'
            : CategoryMapper.mapSubjectsToCategory(subjects),
        mediaType: mediaType,
      );
}
