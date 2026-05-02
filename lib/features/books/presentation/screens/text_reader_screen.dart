import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/book_entity.dart';
import '../providers/audio_provider.dart';
import '../widgets/audio_player_bar.dart';

class TextReaderScreen extends ConsumerStatefulWidget {
  final BookEntity book;
  const TextReaderScreen({super.key, required this.book});

  @override
  ConsumerState<TextReaderScreen> createState() => _TextReaderScreenState();
}

class _TextReaderScreenState extends ConsumerState<TextReaderScreen> {
  String _content = '';
  bool _isLoading = true;
  String? _error;
  final PageController _pageController = PageController();
  List<String> _pages = [];

  @override
  void initState() {
    super.initState();
    _fetchContent();
  }

  Future<void> _fetchContent() async {
    try {
      if (widget.book.textUrl == null) {
        setState(() {
          _error = 'Aucun texte disponible pour ce livre.';
          _isLoading = false;
        });
        return;
      }

      final dio = ref.read(dioProvider);
      final response = await dio.get(widget.book.textUrl!);
      _content = response.data.toString();
      _paginate(_content);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors du chargement du livre: $e';
        _isLoading = false;
      });
    }
  }

  void _paginate(String content) {
    // Pagination améliorée pour éviter de couper les mots
    const int charsPerPage = 1500;
    _pages = [];
    int start = 0;
    while (start < content.length) {
      int end = start + charsPerPage;
      if (end >= content.length) {
        end = content.length;
      } else {
        // Chercher le dernier espace avant la limite pour ne pas couper de mot
        int lastSpace = content.lastIndexOf(' ', end);
        if (lastSpace > start) {
          end = lastSpace;
        }
      }
      _pages.add(content.substring(start, end).trim());
      start = end;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5DC), // Couleur papier
      appBar: AppBar(
        title: Text(widget.book.title, style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.brown.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Stack(
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return _BookPage(
                          content: _pages[index],
                          pageNumber: index + 1,
                          totalPages: _pages.length,
                        );
                      },
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: const AudioPlayerBar(),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(audioProvider.notifier).playTtsFromUrl(
            widget.book.textUrl!,
            bookTitle: widget.book.title,
          );
        },
        child: const Icon(Icons.headphones),
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}

class _BookPage extends StatelessWidget {
  final String content;
  final int pageNumber;
  final int totalPages;

  const _BookPage({
    required this.content,
    required this.pageNumber,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                content,
                style: const TextStyle(
                  fontFamily: 'Serif',
                  fontSize: 18,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          const Divider(),
          Text(
            'Page $pageNumber / $totalPages',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
