import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/books/domain/entities/book_entity.dart';
import '../../features/books/presentation/screens/book_detail_screen.dart';
import '../../features/books/presentation/screens/home_screen.dart';
import '../../features/books/presentation/screens/pdf_reader_screen.dart';
import '../../features/books/presentation/screens/text_reader_screen.dart';
import '../../features/books/presentation/screens/search_screen.dart';
import '../../features/books/presentation/screens/downloads_screen.dart';

/// Routes nommées
class AppRoutes {
  AppRoutes._();
  static const String home = '/';
  static const String search = '/search';
  static const String bookDetail = '/book/:id';
  static const String pdfReader = '/reader/:id';
  static const String textReader = '/text-reader/:id';
  static const String downloads = '/downloads';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            pageBuilder: (context, state) => _buildPage(
              state,
              const HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.search,
            name: 'search',
            pageBuilder: (context, state) => _buildPage(
              state,
              const SearchScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.downloads,
            name: 'downloads',
            pageBuilder: (context, state) => _buildPage(
              state,
              const DownloadsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.bookDetail,
        name: 'book-detail',
        pageBuilder: (context, state) {
          final book = state.extra as BookEntity;
          return _buildPage(state, BookDetailScreen(book: book));
        },
      ),
      GoRoute(
        path: AppRoutes.pdfReader,
        name: 'pdf-reader',
        pageBuilder: (context, state) {
          final book = state.extra as BookEntity;
          return _buildPage(state, PdfReaderScreen(book: book));
        },
      ),
      GoRoute(
        path: AppRoutes.textReader,
        name: 'text-reader',
        pageBuilder: (context, state) {
          final book = state.extra as BookEntity;
          return _buildPage(state, TextReaderScreen(book: book));
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable: ${state.uri}'),
      ),
    ),
  );
});

/// Transition fluide personnalisée
CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 250),
  );
}

/// Shell avec bottom navigation bar
class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: _BottomNav(),
    );
  }
}

class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexFromLocation(location);

    return NavigationBar(
      backgroundColor: const Color(0xFF1A1A2E),
      indicatorColor: const Color(0xFF6C63FF).withOpacity(0.2),
      selectedIndex: currentIndex,
      onDestinationSelected: (i) => _onTap(context, i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: Color(0xFF6C63FF)),
          label: 'Accueil',
        ),
        NavigationDestination(
          icon: Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search, color: Color(0xFF6C63FF)),
          label: 'Rechercher',
        ),
        NavigationDestination(
          icon: Icon(Icons.download_outlined),
          selectedIcon: Icon(Icons.download, color: Color(0xFF6C63FF)),
          label: 'Hors-ligne',
        ),
      ],
    );
  }

  int _indexFromLocation(String location) {
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/downloads')) return 2;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go(AppRoutes.search);
        break;
      case 2:
        context.go(AppRoutes.downloads);
        break;
    }
  }
}
