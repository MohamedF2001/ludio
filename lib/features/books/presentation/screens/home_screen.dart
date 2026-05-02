import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_empty_views.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../providers/book_providers.dart';
import '../widgets/audio_player_bar.dart';
import '../widgets/book_card.dart';
import '../widgets/category_chips.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(booksProvider.notifier).fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(booksProvider);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ─── App Bar ────────────────────────────────────────────
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: AppTheme.bgDark,
                  expandedHeight: 120,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Bibliothèque\n',
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Livres Français',
                                  style: TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(56),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: GestureDetector(
                        onTap: () => context.push(AppRoutes.search),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              SizedBox(width: 16),
                              Icon(Icons.search, color: AppTheme.textMuted),
                              SizedBox(width: 12),
                              Text(
                                'Rechercher des livres…',
                                style: TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ─── Catégories ────────────────────────────────────────
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 16, bottom: 8),
                    child: CategoryChips(),
                  ),
                ),

                // ─── Section titre ─────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.activeCategory == 'Tous'
                              ? 'Tous les livres'
                              : state.activeCategory,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (!state.isLoading)
                          Text(
                            '${state.books.length} livre${state.books.length != 1 ? 's' : ''}',
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // ─── Content ───────────────────────────────────────────
                if (state.isLoading)
                  const SliverToBoxAdapter(child: BookGridSkeleton())
                else if (state.error != null && state.books.isEmpty)
                  SliverToBoxAdapter(
                    child: ErrorView(
                      message: state.error!,
                      onRetry: () =>
                          ref.read(booksProvider.notifier).refresh(),
                    ),
                  )
                else if (state.books.isEmpty)
                  const SliverToBoxAdapter(
                    child: EmptyView(
                      title: 'Aucun livre trouvé',
                      subtitle: 'Essayez une autre catégorie ou recherche.',
                      icon: Icons.search_off,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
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
                            BookCard(book: state.books[index]),
                        childCount: state.books.length,
                      ),
                    ),
                  ),

                // Loading more indicator
                if (state.isLoadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
          // Audio bar persistante
          const AudioPlayerBar(),
        ],
      ),
    );
  }
}
