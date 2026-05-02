import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/book_entity.dart';
import '../providers/audio_provider.dart';
import '../providers/book_providers.dart';

class BookDetailScreen extends ConsumerStatefulWidget {
  final BookEntity book;
  const BookDetailScreen({super.key, required this.book});

  @override
  ConsumerState<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends ConsumerState<BookDetailScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(bookRepositoryProvider).addToRecentHistory(widget.book.id);
    ref.read(analyticsRepositoryProvider).logBookClicked(
          title: widget.book.title,
          category: widget.book.category,
        );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final download = ref.watch(downloadProvider(book.id));
    final progress = ref.watch(readingProgressProvider(book.id));
    final audio = ref.watch(audioProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Image Header ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppTheme.bgDark,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (book.coverImageUrl != null)
                    CachedNetworkImage(
                      imageUrl: book.coverImageUrl!,
                      fit: BoxFit.cover,
                    )
                  else
                    Container(
                      color: AppTheme.bgSurface,
                      child: const Icon(
                        Icons.book,
                        size: 80,
                        color: AppTheme.primary,
                      ),
                    ),
                  // Gradient overlay
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppTheme.bgDark,
                        ],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Contenu ───────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Catégorie
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    book.category,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Titre
                Text(
                  book.title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),

                // Auteur
                Text(
                  book.authorDisplay,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),

                // Stats
                Row(
                  children: [
                    _Stat(
                      icon: Icons.download,
                      label: '${book.downloadCount.toFormattedNumber()} téléch.',
                    ),
                    const SizedBox(width: 24),
                    _Stat(
                      icon: Icons.language,
                      label: book.languages.join(', ').toUpperCase(),
                    ),
                    const SizedBox(width: 24),
                    if (download.isDownloaded)
                      const _Stat(
                        icon: Icons.offline_pin,
                        label: 'Hors-ligne',
                        color: AppTheme.success,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Progression
                if (progress != null && progress.percentage > 0) ...[
                  _ProgressSection(percentage: progress.percentage),
                  const SizedBox(height: 20),
                ],

                // Boutons d'action
                _ActionButtons(
                  book: book,
                  download: download,
                  audio: audio,
                  ref: ref,
                ),

                const SizedBox(height: 24),

                // Sujets
                if (book.subjects.isNotEmpty) ...[
                  const Text(
                    'Sujets',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: book.subjects
                        .take(10)
                        .map((s) => Chip(label: Text(s.truncate(30))))
                        .toList(),
                  ),
                ],

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Stat({
    required this.icon,
    required this.label,
    this.color = AppTheme.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 13),
        ),
      ],
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final double percentage;
  const _ProgressSection({required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.bookmark, color: AppTheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progression de lecture',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: percentage.clamp(0.0, 1.0),
                  backgroundColor: AppTheme.bgDark,
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            percentage.toProgressPercent(),
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends ConsumerWidget {
  final BookEntity book;
  final DownloadState download;
  final AudioState audio;
  final WidgetRef ref;

  const _ActionButtons({
    required this.book,
    required this.download,
    required this.audio,
    required this.ref,
  });

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    return Column(
      children: [
        // Bouton Lire
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (book.hasPdf || book.pdfUrl != null || download.isDownloaded || book.hasText)
                ? () {
                    if (book.hasText && !book.hasPdf && !download.isDownloaded) {
                      context.push('/text-reader/${book.id}', extra: book);
                    } else {
                      context.push('/reader/${book.id}', extra: book);
                    }
                  }
                : null,
            icon: const Icon(Icons.menu_book),
            label: const Text('Lire le livre'),
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            // Bouton Audio
            Expanded(
              child: OutlinedButton.icon(
                onPressed: (book.isAudioBook || book.hasText)
                    ? () async {
                        if (audio.isPlaying && audio.currentBookTitle == book.title) {
                          await widgetRef.read(audioProvider.notifier).pause();
                        } else if (audio.isPaused && audio.currentBookTitle == book.title) {
                          await widgetRef.read(audioProvider.notifier).resume();
                        } else {
                          context.showSnackBar('Chargement audio…');
                          if (book.isAudioBook && book.audioUrl != null) {
                            await widgetRef.read(audioProvider.notifier).playAudio(
                                  book.audioUrl!,
                                  bookTitle: book.title,
                                );
                          } else if (book.textUrl != null) {
                            await widgetRef.read(audioProvider.notifier).playTtsFromUrl(
                                  book.textUrl!,
                                  bookTitle: book.title,
                                );
                          }
                        }
                      }
                    : null,
                icon: Icon(
                  audio.isPlaying &&
                          audio.currentBookTitle == book.title
                      ? Icons.pause
                      : Icons.headphones,
                ),
                label: Text(
                  audio.isPlaying && audio.currentBookTitle == book.title
                      ? 'Pause'
                      : 'Audio',
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Bouton Télécharger / Supprimer
            Expanded(
              child: download.isDownloading
                  ? _DownloadProgress(progress: download.progress)
                  : OutlinedButton.icon(
                      onPressed: () async {
                        if (download.isDownloaded) {
                          await widgetRef
                              .read(downloadProvider(book.id).notifier)
                              .deleteDownload();
                          context.showSnackBar('Supprimé');
                        } else if (book.pdfUrl != null) {
                          await widgetRef
                              .read(downloadProvider(book.id).notifier)
                              .startDownload(book.pdfUrl!);
                          context.showSnackBar('Téléchargement terminé ✓');
                        }
                      },
                      icon: Icon(
                        download.isDownloaded ? Icons.delete_outline : Icons.download,
                        color: download.isDownloaded
                            ? AppTheme.error
                            : AppTheme.primary,
                      ),
                      label: Text(
                        download.isDownloaded ? 'Supprimer' : 'Télécharger',
                        style: TextStyle(
                          color: download.isDownloaded
                              ? AppTheme.error
                              : AppTheme.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: download.isDownloaded
                              ? AppTheme.error
                              : AppTheme.primary,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DownloadProgress extends StatelessWidget {
  final double progress;
  const _DownloadProgress({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(progress * 100).toStringAsFixed(0)}%',
            style: const TextStyle(color: AppTheme.primary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
