/// Exception réseau
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Erreur réseau']);
  @override
  String toString() => 'NetworkException: $message';
}

/// Exception serveur HTTP
class ServerException implements Exception {
  final int statusCode;
  final String message;
  const ServerException({required this.statusCode, this.message = 'Erreur serveur'});
  @override
  String toString() => 'ServerException($statusCode): $message';
}

/// Exception cache/Hive
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Erreur cache']);
  @override
  String toString() => 'CacheException: $message';
}

/// Exception PDF
class PdfException implements Exception {
  final String message;
  const PdfException([this.message = 'Erreur PDF']);
  @override
  String toString() => 'PdfException: $message';
}

/// Exception audio
class AudioException implements Exception {
  final String message;
  const AudioException([this.message = 'Erreur audio']);
  @override
  String toString() => 'AudioException: $message';
}

/// Exception téléchargement
class DownloadException implements Exception {
  final String message;
  const DownloadException([this.message = 'Erreur téléchargement']);
  @override
  String toString() => 'DownloadException: $message';
}
