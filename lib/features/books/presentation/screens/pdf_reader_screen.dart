/*
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book_entity.dart';
import '../providers/audio_provider.dart';
import '../providers/book_providers.dart';
import '../widgets/audio_player_bar.dart';

class PdfReaderScreen extends ConsumerStatefulWidget {
  final BookEntity book;
  const PdfReaderScreen({super.key, required this.book});

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  late final PdfViewerController _pdfController;
  Timer? _progressDebounce;
  int _totalPages = 0;
  int _currentPage = 1;
  bool _isLoaded = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _logBookOpened();
  }

  void _logBookOpened() {
    final progress = ref.read(readingProgressProvider(widget.book.id));
    final analytics = ref.read(analyticsRepositoryProvider);
    final isOffline =
        ref.read(downloadProvider(widget.book.id)).isDownloaded;

    analytics.logBookOpened(
      title: widget.book.title,
      author: widget.book.authorDisplay,
      category: widget.book.category,
      isOffline: isOffline,
    );

    if (progress != null && progress.currentPage > 1) {
      analytics.logResumeReading(
        title: widget.book.title,
        resumePage: progress.currentPage,
      );
    }
  }

  @override
  void dispose() {
    // Log fermeture
    ref.read(analyticsRepositoryProvider).logBookClosed(
          title: widget.book.title,
          progress: _totalPages > 0 ? _currentPage / _totalPages : 0,
          currentPage: _currentPage,
        );
    _pdfController.dispose();
    _progressDebounce?.cancel();
    super.dispose();
  }

  void _onPageChanged(PdfPageChangedDetails details) {
    setState(() => _currentPage = details.newPageNumber);

    // Sauvegarde avec debounce
    _progressDebounce?.cancel();
    _progressDebounce = Timer(const Duration(seconds: 2), () {
      ref.read(readingProgressProvider(widget.book.id).notifier).updateProgress(
            currentPage: _currentPage,
            totalPages: _totalPages,
          );

      ref.read(analyticsRepositoryProvider).logPageChanged(
            title: widget.book.title,
            page: _currentPage,
            totalPages: _totalPages,
          );

      if (_totalPages > 0 && _currentPage >= _totalPages - 1) {
        ref.read(analyticsRepositoryProvider).logReadingCompleted(
              title: widget.book.title,
            );
      }
    });
  }

  void _onDocumentLoaded(PdfDocumentLoadedDetails details) {
    setState(() {
      _totalPages = details.document.pages.count;
      _isLoaded = true;
    });

    // Reprendre à la dernière page
    final progress =
        ref.read(readingProgressProvider(widget.book.id));
    if (progress != null && progress.currentPage > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pdfController.jumpToPage(progress.currentPage);
      });
    }
  }

  double get _progressPercent =>
      _totalPages > 0 ? (_currentPage / _totalPages).clamp(0.0, 1.0) : 0.0;

  String? get _pdfSource {
    final localPath =
        ref.read(bookRepositoryProvider).getLocalPdfPath(widget.book.id);
    return localPath ?? widget.book.pdfUrl;
  }

  @override
  Widget build(BuildContext context) {
    final source = _pdfSource;

    if (source == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lecture')),
        body: const Center(
          child: Text(
            'PDF non disponible pour ce livre.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Stack(
        children: [
          // ─── PDF Viewer ──────────────────────────────────────────────
          GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: source.startsWith('/')
                ? SfPdfViewer.asset(
                    source,
                    controller: _pdfController,
                    onPageChanged: _onPageChanged,
                    onDocumentLoaded: _onDocumentLoaded,
                  )
                : SfPdfViewer.network(
                    source,
                    controller: _pdfController,
                    onPageChanged: _onPageChanged,
                    onDocumentLoaded: _onDocumentLoaded,
                  ),
          ),

          // ─── Barre supérieure ────────────────────────────────────────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            top: _showControls ? 0 : -100,
            left: 0,
            right: 0,
            child: _TopBar(
              book: widget.book,
              currentPage: _currentPage,
              totalPages: _totalPages,
              progressPercent: _progressPercent,
            ),
          ),

          // ─── Barre inférieure ────────────────────────────────────────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            bottom: _showControls ? 0 : -100,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AudioPlayerBar(),
                _BottomBar(
                  book: widget.book,
                  pdfController: _pdfController,
                  currentPage: _currentPage,
                  totalPages: _totalPages,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final BookEntity book;
  final int currentPage;
  final int totalPages;
  final double progressPercent;

  const _TopBar({
    required this.book,
    required this.currentPage,
    required this.totalPages,
    required this.progressPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.bgDark.withOpacity(0.95),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: progressPercent,
                      color: AppTheme.primary,
                      backgroundColor: Colors.white24,
                      minHeight: 3,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16, left: 8),
                child: Text(
                  '$currentPage / $totalPages',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  final BookEntity book;
  final PdfViewerController pdfController;
  final int currentPage;
  final int totalPages;

  const _BottomBar({
    required this.book,
    required this.pdfController,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppTheme.bgDark.withOpacity(0.9),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Page précédente
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: currentPage > 1
                ? () => pdfController.previousPage()
                : null,
          ),
          // Page suivante
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: currentPage < totalPages
                ? () => pdfController.nextPage()
                : null,
          ),
          // Bouton Audio TTS
          IconButton(
            icon: const Icon(Icons.headphones, color: AppTheme.primary),
            onPressed: () async {
              // Lire le titre du livre en TTS (fonctionnalité de démo)
              await ref.read(audioProvider.notifier).speak(
                    'Vous lisez ${book.title} par ${book.authorDisplay}. Page $currentPage sur $totalPages.',
                    bookTitle: book.title,
                  );
            },
          ),
          // Progression texte
          Text(
            '${(totalPages > 0 ? currentPage / totalPages * 100 : 0).toStringAsFixed(0)}%',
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
*/

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book_entity.dart';
import '../providers/audio_provider.dart';
import '../providers/book_providers.dart';
import '../widgets/audio_player_bar.dart';

class PdfReaderScreen extends ConsumerStatefulWidget {
  final BookEntity book;

  const PdfReaderScreen({
    super.key,
    required this.book,
  });

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  late final PdfViewerController _pdfController;
  Timer? _progressDebounce;

  int _totalPages = 0;
  int _currentPage = 1;
  bool _isLoaded = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logBookOpened();
    });
  }

  // ───────────────────────── Analytics ouverture ─────────────────────────
  void _logBookOpened() {
    final analytics = ref.read(analyticsRepositoryProvider);

    final progress =
    ref.read(readingProgressProvider(widget.book.id));

    final isOffline =
        ref.read(downloadProvider(widget.book.id)).isDownloaded;

    analytics.logBookOpened(
      title: widget.book.title,
      author: widget.book.authorDisplay,
      category: widget.book.category,
      isOffline: isOffline,
    );

    final lastPage = progress?.currentPage ?? 1;

    if (lastPage > 1) {
      analytics.logResumeReading(
        title: widget.book.title,
        resumePage: lastPage,
      );
    }
  }

  // ───────────────────────── Dispose ─────────────────────────
  @override
  void dispose() {
    final analytics = ref.read(analyticsRepositoryProvider);

    analytics.logBookClosed(
      title: widget.book.title,
      progress: _totalPages > 0
          ? _currentPage / _totalPages
          : 0,
      currentPage: _currentPage,
    );

    _progressDebounce?.cancel();
    _pdfController.dispose();

    super.dispose();
  }

  // ───────────────────────── Page change ─────────────────────────
  void _onPageChanged(PdfPageChangedDetails details) {
    final newPage = details.newPageNumber;

    if (newPage == _currentPage) return;

    setState(() => _currentPage = newPage);

    _progressDebounce?.cancel();
    _progressDebounce = Timer(const Duration(seconds: 2), () {
      ref
          .read(readingProgressProvider(widget.book.id).notifier)
          .updateProgress(
        currentPage: _currentPage,
        totalPages: _totalPages,
      );

      final analytics =
      ref.read(analyticsRepositoryProvider);

      analytics.logPageChanged(
        title: widget.book.title,
        page: _currentPage,
        totalPages: _totalPages,
      );

      if (_totalPages > 0 &&
          _currentPage >= _totalPages - 1) {
        analytics.logReadingCompleted(
          title: widget.book.title,
        );
      }
    });
  }

  // ───────────────────────── Document loaded ─────────────────────────
  void _onDocumentLoaded(PdfDocumentLoadedDetails details) {
    if (!mounted) return;

    setState(() {
      _totalPages = details.document.pages.count;
      _isLoaded = true;
    });

    final progress =
    ref.read(readingProgressProvider(widget.book.id));

    final targetPage = progress?.currentPage ?? 1;

    if (targetPage > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pdfController.jumpToPage(targetPage);
      });
    }
  }

  // ───────────────────────── Helpers ─────────────────────────
  double get _progressPercent =>
      _totalPages > 0
          ? (_currentPage / _totalPages).clamp(0.0, 1.0)
          : 0.0;

  String? get _pdfSource {
    final localPath = ref
        .read(bookRepositoryProvider)
        .getLocalPdfPath(widget.book.id);

    return localPath ?? widget.book.pdfUrl;
  }

  bool get _isLocalFile =>
      _pdfSource != null && _pdfSource!.startsWith('/');

  // ───────────────────────── UI ─────────────────────────
  @override
  Widget build(BuildContext context) {
    final source = _pdfSource;

    if (source == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lecture')),
        body: const Center(
          child: Text(
            'PDF non disponible pour ce livre.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Stack(
        children: [
          // ───── PDF VIEWER ─────
          GestureDetector(
            onTap: () {
              setState(() {
                _showControls = !_showControls;
              });
            },
            child: _isLocalFile
                ? SfPdfViewer.file(
              File(source),
              controller: _pdfController,
              onPageChanged: _onPageChanged,
              onDocumentLoaded: _onDocumentLoaded,
            )
                : SfPdfViewer.network(
              source,
              controller: _pdfController,
              onPageChanged: _onPageChanged,
              onDocumentLoaded: _onDocumentLoaded,
            ),
          ),

          // ───── TOP BAR ─────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            top: _showControls ? 0 : -120,
            left: 0,
            right: 0,
            child: _TopBar(
              book: widget.book,
              currentPage: _currentPage,
              totalPages: _totalPages,
              progressPercent: _progressPercent,
            ),
          ),

          // ───── BOTTOM BAR ─────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            bottom: _showControls ? 0 : -150,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AudioPlayerBar(),
                _BottomBar(
                  book: widget.book,
                  pdfController: _pdfController,
                  currentPage: _currentPage,
                  totalPages: _totalPages,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final BookEntity book;
  final int currentPage;
  final int totalPages;
  final double progressPercent;

  const _TopBar({
    required this.book,
    required this.currentPage,
    required this.totalPages,
    required this.progressPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.bgDark.withOpacity(0.95),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: progressPercent,
                      color: AppTheme.primary,
                      backgroundColor: Colors.white24,
                      minHeight: 3,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16, left: 8),
                child: Text(
                  '$currentPage / $totalPages',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  final BookEntity book;
  final PdfViewerController pdfController;
  final int currentPage;
  final int totalPages;

  const _BottomBar({
    required this.book,
    required this.pdfController,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppTheme.bgDark.withOpacity(0.9),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Page précédente
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: currentPage > 1
                ? () => pdfController.previousPage()
                : null,
          ),
          // Page suivante
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: currentPage < totalPages
                ? () => pdfController.nextPage()
                : null,
          ),
          // Bouton Audio TTS
          IconButton(
            icon: const Icon(Icons.headphones, color: AppTheme.primary),
            onPressed: () async {
              // Lire le titre du livre en TTS (fonctionnalité de démo)
              await ref.read(audioProvider.notifier).speak(
                'Vous lisez ${book.title} par ${book.authorDisplay}. Page $currentPage sur $totalPages.',
                bookTitle: book.title,
              );
            },
          ),
          // Progression texte
          Text(
            '${(totalPages > 0 ? currentPage / totalPages * 100 : 0).toStringAsFixed(0)}%',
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


