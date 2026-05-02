import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../injection_container.dart';

enum AudioStatus { stopped, playing, paused, loading }

class AudioState {
  final AudioStatus status;
  final double speed;
  final String? currentBookTitle;
  final String? error;
  final bool isTts;

  const AudioState({
    this.status = AudioStatus.stopped,
    this.speed = 1.0,
    this.currentBookTitle,
    this.error,
    this.isTts = true,
  });

  bool get isPlaying => status == AudioStatus.playing;
  bool get isPaused => status == AudioStatus.paused;
  bool get isLoading => status == AudioStatus.loading;

  AudioState copyWith({
    AudioStatus? status,
    double? speed,
    String? currentBookTitle,
    String? error,
    bool? isTts,
  }) =>
      AudioState(
        status: status ?? this.status,
        speed: speed ?? this.speed,
        currentBookTitle: currentBookTitle ?? this.currentBookTitle,
        error: error,
        isTts: isTts ?? this.isTts,
      );
}

class AudioNotifier extends StateNotifier<AudioState> {
  final FlutterTts _tts;
  final AudioPlayer _audioPlayer;
  final Ref _ref;
  String? _currentBookTitle;

  AudioNotifier(this._ref)
      : _tts = FlutterTts(),
        _audioPlayer = AudioPlayer(),
        super(AudioState(speed: HiveStorage.getAudioSpeed())) {
    _initTts();
    _initAudioPlayer();
  }

  void _initTts() {
    _tts.setLanguage('fr-FR');
    _tts.setSpeechRate(state.speed);
    _tts.setPitch(1.0);
    _tts.setVolume(1.0);

    _tts.setStartHandler(() {
      state = state.copyWith(status: AudioStatus.playing, isTts: true);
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

  void _initAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((s) {
      if (s == PlayerState.playing) {
        state = state.copyWith(status: AudioStatus.playing, isTts: false);
      } else if (s == PlayerState.paused) {
        state = state.copyWith(status: AudioStatus.paused);
      } else if (s == PlayerState.completed) {
        state = state.copyWith(status: AudioStatus.stopped);
        if (_currentBookTitle != null) {
          _ref
              .read(analyticsRepositoryProvider)
              .logAudioCompleted(title: _currentBookTitle!);
        }
      }
    });

    _audioPlayer.onLog.listen((msg) {
       FirebaseCrashlytics.instance.log('AudioPlayer log: $msg');
    });
  }

  Future<void> playAudio(String url, {required String bookTitle}) async {
    try {
      await stop();
      _currentBookTitle = bookTitle;
      state = state.copyWith(status: AudioStatus.loading, currentBookTitle: bookTitle, isTts: false);

      await _audioPlayer.setPlaybackRate(state.speed);
      await _audioPlayer.play(UrlSource(url));

      await _ref
          .read(analyticsRepositoryProvider)
          .logAudioStarted(title: bookTitle, speed: state.speed);
    } catch (e, stack) {
      state = state.copyWith(status: AudioStatus.stopped, error: e.toString());
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'playAudio');
    }
  }

  Future<void> playTtsFromUrl(String url, {required String bookTitle}) async {
    try {
      await stop();
      _currentBookTitle = bookTitle;
      state = state.copyWith(status: AudioStatus.loading, currentBookTitle: bookTitle, isTts: true);

      final dio = _ref.read(dioProvider);
      final response = await dio.get(url);
      final text = response.data.toString();

      await speak(text, bookTitle: bookTitle);
    } catch (e, stack) {
      state = state.copyWith(status: AudioStatus.stopped, error: e.toString());
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'playTtsFromUrl');
    }
  }

  Future<void> speak(String text, {required String bookTitle}) async {
    try {
      _currentBookTitle = bookTitle;
      await _tts.setSpeechRate(state.speed);
      await _tts.speak(text);
      state = state.copyWith(
        status: AudioStatus.playing,
        currentBookTitle: bookTitle,
        isTts: true,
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
      if (state.isTts) {
        await _tts.pause();
      } else {
        await _audioPlayer.pause();
      }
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
      if (state.isTts) {
        await _tts.speak(''); // Simple resume hack for flutter_tts
      } else {
        await _audioPlayer.resume();
      }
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
    await _audioPlayer.stop();
    state = state.copyWith(status: AudioStatus.stopped);
  }

  Future<void> setSpeed(double speed) async {
    await _tts.setSpeechRate(speed);
    await _audioPlayer.setPlaybackRate(speed);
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
