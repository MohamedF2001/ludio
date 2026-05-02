import 'analytics_events.dart';
import 'analytics_service.dart';

/// Repository haut niveau exposant des méthodes sémantiques d'analytics
class AnalyticsRepository {
  final AnalyticsService _service;

  const AnalyticsRepository(this._service);

  // ─── Lecture ──────────────────────────────────────────────────────────────

  Future<void> logBookOpened({
    required String title,
    required String author,
    required String category,
    required bool isOffline,
  }) =>
      _service.logEvent(AnalyticsEvents.bookOpened, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.author: author,
        AnalyticsParams.category: category,
        AnalyticsParams.offlineStatus: isOffline.toString(),
      });

  Future<void> logBookClosed({
    required String title,
    required double progress,
    required int currentPage,
  }) =>
      _service.logEvent(AnalyticsEvents.bookClosed, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.readingProgress: progress.toStringAsFixed(1),
        AnalyticsParams.currentPage: currentPage,
      });

  Future<void> logReadingProgress({
    required String title,
    required double progress,
    required int currentPage,
    required int totalPages,
  }) =>
      _service.logEvent(AnalyticsEvents.readingProgress, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.readingProgress: progress.toStringAsFixed(1),
        AnalyticsParams.currentPage: currentPage,
        AnalyticsParams.totalPages: totalPages,
      });

  Future<void> logReadingCompleted({required String title}) =>
      _service.logEvent(AnalyticsEvents.readingCompleted, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  Future<void> logPageChanged({
    required String title,
    required int page,
    required int totalPages,
  }) =>
      _service.logEvent(AnalyticsEvents.pageChanged, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.currentPage: page,
        AnalyticsParams.totalPages: totalPages,
      });

  Future<void> logResumeReading({
    required String title,
    required int resumePage,
  }) =>
      _service.logEvent(AnalyticsEvents.resumeReading, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.currentPage: resumePage,
      });

  // ─── Audio ────────────────────────────────────────────────────────────────

  Future<void> logAudioStarted({
    required String title,
    required double speed,
  }) =>
      _service.logEvent(AnalyticsEvents.audioStarted, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.audioSpeed: speed.toString(),
      });

  Future<void> logAudioPaused({required String title}) =>
      _service.logEvent(AnalyticsEvents.audioPaused, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  Future<void> logAudioResumed({required String title}) =>
      _service.logEvent(AnalyticsEvents.audioResumed, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  Future<void> logAudioSpeedChanged({
    required String title,
    required double speed,
  }) =>
      _service.logEvent(AnalyticsEvents.audioSpeedChanged, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.audioSpeed: speed.toString(),
      });

  Future<void> logAudioCompleted({required String title}) =>
      _service.logEvent(AnalyticsEvents.audioCompleted, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  // ─── Téléchargement ───────────────────────────────────────────────────────

  Future<void> logDownloadStarted({required String title}) =>
      _service.logEvent(AnalyticsEvents.bookDownloadStarted, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  Future<void> logDownloadCompleted({required String title}) =>
      _service.logEvent(AnalyticsEvents.bookDownloadCompleted, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  Future<void> logDownloadFailed({
    required String title,
    required String error,
  }) =>
      _service.logEvent(AnalyticsEvents.bookDownloadFailed, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.errorMessage: error,
      });

  Future<void> logOfflineDeleted({required String title}) =>
      _service.logEvent(AnalyticsEvents.bookDeletedOffline, parameters: {
        AnalyticsParams.bookTitle: title,
      });

  // ─── Recherche ────────────────────────────────────────────────────────────

  Future<void> logSearchUsed({required String query}) =>
      _service.logEvent(AnalyticsEvents.searchUsed, parameters: {
        AnalyticsParams.searchQuery: query,
      });

  Future<void> logCategoryClicked({required String category}) =>
      _service.logEvent(AnalyticsEvents.categoryClicked, parameters: {
        AnalyticsParams.category: category,
      });

  Future<void> logBookClicked({
    required String title,
    required String category,
  }) =>
      _service.logEvent(AnalyticsEvents.bookClicked, parameters: {
        AnalyticsParams.bookTitle: title,
        AnalyticsParams.category: category,
      });

  // ─── Session ──────────────────────────────────────────────────────────────

  Future<void> logAppOpened() =>
      _service.logEvent(AnalyticsEvents.appOpened);

  Future<void> logSessionStarted() =>
      _service.logEvent(AnalyticsEvents.sessionStarted);

  Future<void> logSessionEnded({required int durationSeconds}) =>
      _service.logEvent(AnalyticsEvents.sessionEnded, parameters: {
        AnalyticsParams.sessionDuration: durationSeconds,
      });

  // ─── Crashlytics ──────────────────────────────────────────────────────────

  Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) =>
      _service.recordError(error, stack, reason: reason, fatal: fatal);
}
