import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Hiérarchie des erreurs applicatives (Clean Architecture)
@freezed
class Failure with _$Failure {
  /// Erreur réseau (pas de connexion, timeout)
  const factory Failure.network({
    @Default('Erreur réseau. Vérifiez votre connexion.') String message,
  }) = NetworkFailure;

  /// Erreur serveur (4xx / 5xx)
  const factory Failure.server({
    required int statusCode,
    @Default('Erreur serveur.') String message,
  }) = ServerFailure;

  /// Erreur cache / stockage local
  const factory Failure.cache({
    @Default('Erreur de stockage local.') String message,
  }) = CacheFailure;

  /// Erreur lors de la lecture PDF
  const factory Failure.pdf({
    @Default('Impossible de charger le PDF.') String message,
  }) = PdfFailure;

  /// Erreur audio TTS
  const factory Failure.audio({
    @Default('Erreur audio.') String message,
  }) = AudioFailure;

  /// Erreur de téléchargement
  const factory Failure.download({
    @Default('Erreur lors du téléchargement.') String message,
  }) = DownloadFailure;

  /// Erreur inconnue
  const factory Failure.unknown({
    @Default('Une erreur inattendue est survenue.') String message,
  }) = UnknownFailure;
}
