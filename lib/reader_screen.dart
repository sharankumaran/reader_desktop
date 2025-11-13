import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:reader_desktop/book_model/bookpage.dart';
import 'package:flip_card/flip_card.dart';

class ReaderHome extends StatefulWidget {
  const ReaderHome({super.key});

  @override
  State<ReaderHome> createState() => _ReaderHomeState();
}

class _ReaderHomeState extends State<ReaderHome> {
  Book? book;
  final PageController _pageController = PageController();
  int currentPage = 0;

  Future<void> loadBook() async {
    final XTypeGroup typeGroup = XTypeGroup(
      label: 'JSON',
      extensions: ['json'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) return;

    try {
      final content = await file.readAsString();
      final decoded = jsonDecode(content);
      setState(() {
        book = Book.fromJson(decoded);
        currentPage = 0;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error loading JSON: $e')));
    }
  }

  Widget renderWidget(WidgetItem w) {
    switch (w.type) {
      case 'textblock':
        return Positioned(
          left: w.left,
          top: w.top,
          width: w.width,
          child: Text(
            w.props['text'] ?? '',
            style: TextStyle(
              fontSize: (w.props['fontSize'] ?? 16).toDouble(),
              color: Colors.black,
              fontFamily: w.props['fontFamily'] ?? 'DM Sans',
              height: 1.4,
            ),
          ),
        );

      case 'imageBlock':
        final url = w.props['url'] ?? '';
        Widget imageWidget;

        if (url.startsWith('http')) {
          imageWidget = Image.network(
            url,
            width: w.width,
            height: w.height,
            fit: BoxFit.cover,
            errorBuilder: (StackTrace, _, _) =>
                const Icon(Icons.broken_image, color: Colors.red),
          );
        } else {
          final file = File(url);
          if (file.existsSync()) {
            imageWidget = Image.file(
              file,
              width: w.width,
              height: w.height,
              fit: BoxFit.cover,
            );
          } else {
            imageWidget = Container(
              width: w.width,
              height: w.height,
              color: Colors.grey.shade300,
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: Colors.black54,
              ),
            );
          }
        }

        return Positioned(
          left: w.left,
          top: w.top,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageWidget,
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget buildPageContent(PageItem page, int index) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 600),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              SizedBox(width: page.pageSizeX, height: page.pageSizeY),
              ...page.widgets.map(renderWidget).toList(),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Page ${index + 1} / ${book!.pages.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBookView() {
    if (book == null) {
      return const Center(
        child: Text(
          '📘 Tap the folder icon to load your book JSON.',
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      physics: const BouncingScrollPhysics(),
      onPageChanged: (i) => setState(() => currentPage = i),
      itemCount: book!.pages.length,
      itemBuilder: (context, index) {
        final page = book!.pages[index];
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
          child: FlipCard(
            key: ValueKey(index),
            speed: 500,
            front: buildPageContent(page, index),
            back: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                "📄 Back of Page",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f4f9),
      appBar: AppBar(
        title: const Text('📖 Reader'),
        backgroundColor: Colors.deepPurple,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: loadBook,
            tooltip: "Load JSON Book",
          ),
        ],
      ),
      body: buildBookView(),
      floatingActionButton: book == null
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 280),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FloatingActionButton.small(
                    heroTag: "prev",
                    backgroundColor: Colors.deepPurple,
                    onPressed: () {
                      if (currentPage > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: const Icon(Icons.arrow_back),
                  ),
                  FloatingActionButton.small(
                    heroTag: "next",
                    backgroundColor: Colors.deepPurple,
                    onPressed: () {
                      if (currentPage < (book!.pages.length - 1)) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
    );
  }
}
