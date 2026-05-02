import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_empty_views.dart';
import '../providers/book_providers.dart';
import '../widgets/book_card.dart';

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadedIds = ref.watch(downloadedBookIdsProvider);
    final booksState = ref.watch(booksProvider);

    // Filtrer les livres téléchargés depuis le cache
    final downloadedBooks = booksState.books
        .where((b) => downloadedIds.contains(b.id))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hors-ligne',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${downloadedBooks.length} livre${downloadedBooks.length != 1 ? 's' : ''} téléchargé${downloadedBooks.length != 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (downloadedBooks.isEmpty)
              const SliverFillRemaining(
                child: EmptyView(
                  title: 'Aucun livre hors-ligne',
                  subtitle:
                      'Téléchargez des livres depuis leur page de détail pour les lire sans connexion.',
                  icon: Icons.cloud_download_outlined,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        BookCard(book: downloadedBooks[index]),
                    childCount: downloadedBooks.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
