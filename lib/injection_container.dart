import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/network/dio_client.dart';
import 'core/storage/hive_storage.dart';
import 'features/books/data/models/book_progress_model.dart';
import 'features/books/data/models/downloaded_book_model.dart';

/// Initialise toutes les dépendances globales au démarrage de l'application.
Future<void> initDependencies() async {
  // Enregistrer les adapters Hive
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(BookProgressModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DownloadedBookModelAdapter());
  }

  // Ouvrir les boîtes Hive
  await HiveStorage.openBoxes();
}

/// Provider global pour Dio
final dioProvider = Provider<Dio>((ref) {
  return DioClient.create();
});
