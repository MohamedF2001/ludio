import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';

/// Gestionnaire centralisé du stockage Hive
class HiveStorage {
  HiveStorage._();

  static Future<void> init() async {
    await Hive.initFlutter();
  }

  static Future<void> openBoxes() async {
    await Hive.openBox(AppConstants.progressBox);
    await Hive.openBox(AppConstants.downloadsBox);
    await Hive.openBox(AppConstants.settingsBox);
    await Hive.openBox(AppConstants.historyBox);
  }

  // ─── Anonymous ID ──────────────────────────────────────────────────────────

  /// Retourne l'identifiant anonyme, le génère s'il n'existe pas encore.
  static String getOrCreateAnonymousId() {
    final box = Hive.box(AppConstants.settingsBox);
    final existing = box.get(AppConstants.anonymousIdKey) as String?;
    if (existing != null) return existing;

    final newId = const Uuid().v4();
    box.put(AppConstants.anonymousIdKey, newId);
    return newId;
  }

  // ─── Progression de lecture ────────────────────────────────────────────────

  static Box get progressBox => Hive.box(AppConstants.progressBox);
  static Box get downloadsBox => Hive.box(AppConstants.downloadsBox);
  static Box get settingsBox => Hive.box(AppConstants.settingsBox);
  static Box get historyBox => Hive.box(AppConstants.historyBox);

  // ─── Paramètres audio ──────────────────────────────────────────────────────

  static double getAudioSpeed() {
    return settingsBox.get(
      AppConstants.audioSpeedKey,
      defaultValue: AppConstants.defaultAudioSpeed,
    ) as double;
  }

  static Future<void> saveAudioSpeed(double speed) async {
    await settingsBox.put(AppConstants.audioSpeedKey, speed);
  }
}
