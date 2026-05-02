import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/audio_provider.dart';

/// Barre d'audio persistante affichée quand la TTS est active
class AudioPlayerBar extends ConsumerWidget {
  const AudioPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioProvider);

    if (audio.status == AudioStatus.stopped &&
        audio.currentBookTitle == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icône
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.headphones, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          // Titre
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  audio.currentBookTitle ?? 'Lecture audio',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Vitesse: ×${audio.speed}',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Contrôles vitesse
          GestureDetector(
            onTap: () => _cycleSpeed(ref, audio.speed),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primary.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '×${audio.speed}',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Pause / Play
          IconButton(
            icon: audio.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primary,
                    ),
                  )
                : Icon(
                    audio.isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: AppTheme.primary,
                    size: 36,
                  ),
            onPressed: audio.isLoading
                ? null
                : () {
                    if (audio.isPlaying) {
                      ref.read(audioProvider.notifier).pause();
                    } else if (audio.isPaused) {
                      ref.read(audioProvider.notifier).resume();
                    }
                  },
          ),
          // Stop
          IconButton(
            icon: const Icon(Icons.stop_circle_outlined,
                color: AppTheme.textMuted, size: 28),
            onPressed: () => ref.read(audioProvider.notifier).stop(),
          ),
        ],
      ),
    );
  }

  void _cycleSpeed(WidgetRef ref, double current) {
    final speeds = AppConstants.audioSpeeds;
    final currentIdx = speeds.indexOf(current);
    final nextIdx = (currentIdx + 1) % speeds.length;
    ref.read(audioProvider.notifier).setSpeed(speeds[nextIdx]);
  }
}
