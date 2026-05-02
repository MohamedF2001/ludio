import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_empty_views.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../providers/book_providers.dart';
import '../widgets/book_card.dart';
import '../widgets/category_chips.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasSearched = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) return;
    setState(() => _hasSearched = true);
    ref.read(booksProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(booksProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── Header ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  const Text(
                    'Rechercher',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            // ─── Barre de recherche ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                onSubmitted: _onSearch,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Voltaire, Hugo, Dumas…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _hasSearched = false);
                            ref.read(booksProvider.notifier).search('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const CategoryChips(),
            const SizedBox(height: 12),
            // ─── Résultats ───────────────────────────────────────────────
            Expanded(
              child: Builder(builder: (context) {
                if (!_hasSearched && state.books.isEmpty) {
                  return const EmptyView(
                    title: 'Recherchez un livre',
                    subtitle:
                        'Entrez un auteur, un titre ou un mot-clé pour explorer la bibliothèque.',
                    icon: Icons.auto_stories,
                  );
                }

                if (state.isLoading) {
                  return const BookGridSkeleton();
                }

                if (state.error != null && state.books.isEmpty) {
                  return ErrorView(
                    message: state.error!,
                    onRetry: () => _onSearch(_controller.text),
                  );
                }

                if (state.books.isEmpty) {
                  return EmptyView(
                    title: 'Aucun résultat',
                    subtitle:
                        'Aucun livre trouvé pour « ${_controller.text} ».',
                    icon: Icons.search_off,
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: state.books.length,
                  itemBuilder: (context, index) =>
                      BookCard(book: state.books[index]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
