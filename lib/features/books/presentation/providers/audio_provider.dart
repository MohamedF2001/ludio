import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/storage/hive_storage.dart';

enum AudioStatus { stopped, playing, paused }

class AudioState {
  final AudioStatus status;
  final double speed;
  final String? currentBookTitle;
  final String? error;

  const AudioState({
    this.status = AudioStatus.stopped,
    this.speed = 1.0,
    this.currentBookTitle,
    this.error,
  });

  bool get isPlaying => status == AudioStatus.playing;
  bool get isPaused => status == AudioStatus.paused;

  AudioState copyWith({
    AudioStatus? status,
    double? speed,
    String? currentBookTitle,
    String? error,
  }) =>
      AudioState(
        status: status ?? this.status,
        speed: speed ?? this.speed,
        currentBookTitle: currentBookTitle ?? this.currentBookTitle,
        error: error,
      );
}

class AudioNotifier extends StateNotifier<AudioState> {
  final FlutterTts _tts;
  final Ref _ref;
  String? _currentBookTitle;

  AudioNotifier(this._ref)
      : _tts = FlutterTts(),
        super(AudioState(speed: HiveStorage.getAudioSpeed())) {
    _initTts();
  }

  void _initTts() {
    _tts.setLanguage('fr-FR');
    _tts.setSpeechRate(state.speed);
    _tts.setPitch(1.0);
    _tts.setVolume(1.0);

    _tts.setStartHandler(() {
      state = state.copyWith(status: AudioStatus.playing);
    });

    _tts.setCompletionHandler(() {
      state = state.copyWith(status: AudioStatus.stopped);
      if (_currentBookTitle != null) {
        _ref
            .read(analyticsRepositoryProvider)
            .logAudioCompleted(title: _currentBookTitle!);
      }
    });

    _tts.setErrorHandler((msg) {
      state = state.copyWith(status: AudioStatus.stopped, error: msg);
      FirebaseCrashlytics.instance.log('TTS error: $msg');
    });
  }

  Future<void> speak(String text, {required String bookTitle}) async {
    try {
      _currentBookTitle = bookTitle;
      await _tts.setSpeechRate(state.speed);
      await _tts.speak(text);
      state = state.copyWith(
        status: AudioStatus.playing,
        currentBookTitle: bookTitle,
      );
      await _ref
          .read(analyticsRepositoryProvider)
          .logAudioStarted(title: bookTitle, speed: state.speed);
    } catch (e, stack) {
      state = state.copyWith(error: e.toString());
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'TTS speak');
    }
  }

  Future<void> pause() async {
    try {
      await _tts.pause();
      state = state.copyWith(status: AudioStatus.paused);
      if (_currentBookTitle != null) {
        await _ref
            .read(analyticsRepositoryProvider)
            .logAudioPaused(title: _currentBookTitle!);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> resume() async {
    try {
      await _tts.speak('');
      state = state.copyWith(status: AudioStatus.playing);
      if (_currentBookTitle != null) {
        await _ref
            .read(analyticsRepositoryProvider)
            .logAudioResumed(title: _currentBookTitle!);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> stop() async {
    await _tts.stop();
    state = state.copyWith(status: AudioStatus.stopped);
  }

  Future<void> setSpeed(double speed) async {
    await _tts.setSpeechRate(speed);
    await HiveStorage.saveAudioSpeed(speed);
    state = state.copyWith(speed: speed);
    if (_currentBookTitle != null) {
      await _ref.read(analyticsRepositoryProvider).logAudioSpeedChanged(
            title: _currentBookTitle!,
            speed: speed,
          );
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}

final audioProvider =
    StateNotifierProvider<AudioNotifier, AudioState>(
  (ref) => AudioNotifier(ref),
);
