import '../constants/app_constants.dart';

/// Mappe les sujets d'un livre vers une catégorie lisible
class CategoryMapper {
  CategoryMapper._();

  static String mapSubjectsToCategory(List<String> subjects) {
    final normalized = subjects
        .map((s) => s.toLowerCase())
        .toList();

    for (final entry in AppConstants.categoryKeywords.entries) {
      final keywords = entry.value;
      final hasMatch = normalized.any(
        (subject) => keywords.any((kw) => subject.contains(kw)),
      );
      if (hasMatch) return entry.key;
    }

    return 'Autres';
  }

  static String categoryEmoji(String category) {
    const map = {
      'Tous': '📚',
      'Roman': '📖',
      'Philosophie': '🧠',
      'Science': '🔬',
      'Histoire': '🏛️',
      'Poésie': '🎭',
      'Éducation': '🎓',
      'Théâtre': '🎪',
      'Contes': '✨',
      'Audio': '🎧',
      'Autres': '📄',
    };
    return map[category] ?? '📄';
  }
}
