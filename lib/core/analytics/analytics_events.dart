/// Constantes de tous les événements Firebase Analytics
class AnalyticsEvents {
  AnalyticsEvents._();

  // ─── Lecture ──────────────────────────────────────────────────────────────
  static const String bookOpened = 'book_opened';
  static const String bookClosed = 'book_closed';
  static const String readingProgress = 'reading_progress';
  static const String readingCompleted = 'reading_completed';
  static const String pageChanged = 'page_changed';
  static const String resumeReading = 'resume_reading';

  // ─── Audio ────────────────────────────────────────────────────────────────
  static const String audioStarted = 'audio_started';
  static const String audioPaused = 'audio_paused';
  static const String audioResumed = 'audio_resumed';
  static const String audioCompleted = 'audio_completed';
  static const String audioSpeedChanged = 'audio_speed_changed';

  // ─── Téléchargement ───────────────────────────────────────────────────────
  static const String bookDownloadStarted = 'book_download_started';
  static const String bookDownloadCompleted = 'book_download_completed';
  static const String bookDownloadFailed = 'book_download_failed';
  static const String bookDeletedOffline = 'book_deleted_offline';

  // ─── Recherche / Navigation ───────────────────────────────────────────────
  static const String searchUsed = 'search_used';
  static const String categoryClicked = 'category_clicked';
  static const String bookClicked = 'book_clicked';

  // ─── Session ──────────────────────────────────────────────────────────────
  static const String appOpened = 'app_opened';
  static const String sessionStarted = 'session_started';
  static const String sessionEnded = 'session_ended';
}

/// Clés des paramètres analytiques
class AnalyticsParams {
  AnalyticsParams._();

  static const String bookTitle = 'book_title';
  static const String author = 'author';
  static const String category = 'category';
  static const String readingProgress = 'reading_progress';
  static const String currentPage = 'current_page';
  static const String audioSpeed = 'audio_speed';
  static const String offlineStatus = 'offline_status';
  static const String sessionDuration = 'session_duration';
  static const String deviceAnonymousId = 'device_anonymous_id';
  static const String searchQuery = 'search_query';
  static const String totalPages = 'total_pages';
  static const String errorMessage = 'error_message';
}
