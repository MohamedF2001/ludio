/// Constantes globales de l'application
class AppConstants {
  AppConstants._();

  // API
  static const String gutendexBaseUrl = 'https://gutendex.com';
  static const String booksEndpoint = '/books/';
  static const String languageFr = 'fr';

  // Hive Boxes
  static const String progressBox = 'book_progress';
  static const String downloadsBox = 'downloaded_books';
  static const String settingsBox = 'settings';
  static const String historyBox = 'reading_history';

  // Hive Keys
  static const String anonymousIdKey = 'anonymous_user_id';
  static const String audioSpeedKey = 'audio_speed';

  // Pagination
  static const int pageSize = 20;

  // Catégories
  static const List<String> categories = [
    'Tous',
    'Roman',
    'Philosophie',
    'Science',
    'Histoire',
    'Poésie',
    'Éducation',
    'Théâtre',
    'Contes',
    'Audio',
    'Autres',
  ];

  // Mapping sujets → catégories
  static const Map<String, List<String>> categoryKeywords = {
    'Roman': ['fiction', 'roman', 'novel', 'story', 'love', 'amour'],
    'Philosophie': ['philosophy', 'philosophie', 'ethics', 'moral'],
    'Science': ['science', 'nature', 'biology', 'physics', 'chemistry', 'natural'],
    'Histoire': ['history', 'histoire', 'historical', 'war', 'guerre', 'revolution'],
    'Poésie': ['poetry', 'poésie', 'poem', 'poème', 'verse'],
    'Éducation': ['education', 'teaching', 'learning', 'school'],
    'Théâtre': ['drama', 'theatre', 'play', 'théâtre'],
    'Contes': ['fairy', 'tales', 'contes', 'fables', 'children'],
  };

  // Audio
  static const double defaultAudioSpeed = 1.0;
  static const List<double> audioSpeeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  // Download folder name
  static const String downloadFolderName = 'livres_pdf';
}
