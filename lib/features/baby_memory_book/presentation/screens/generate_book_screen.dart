import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/baby_memory_book.dart';
import 'package:share_plus/share_plus.dart';

class GenerateBookScreen extends StatelessWidget {
  final BabyMemoryBook book;

  const GenerateBookScreen({super.key, required this.book});

  void _shareBook() {
    final text = 'Libri i Kujtimeve të Bebit tim: ${book.title}\n\n'
        '${book.generatedStory}\n\n'
        'Krijuar me dashuri në aplikacionin "Shtatzania Ime" me ndihmën e AI.';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Libri juaj AI'),
        actions: [
          IconButton(
            onPressed: _shareBook,
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildCoverCard(),
            const SizedBox(height: 32),
            _buildStorySection(),
            const SizedBox(height: 32),
            _buildMemoryHighlights(),
            const SizedBox(height: 40),
            _buildExportButton(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverCard() {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [BabyTheme.primary.withOpacity(0.2), BabyTheme.primary.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: const Icon(Icons.auto_stories_rounded, size: 100, color: BabyTheme.primary),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  book.title.toUpperCase(),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                const Text('Një rrugëtim i mrekullueshëm', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Historia e Bebit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Text(
            book.generatedStory,
            style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildMemoryHighlights() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Momentet Kryesore', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: book.memories.take(5).length,
            itemBuilder: (context, index) {
              final memory = book.memories[index];
              return Container(
                width: 150,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: memory.mediaUrl != null 
                    ? DecorationImage(image: NetworkImage(memory.mediaUrl!), fit: BoxFit.cover)
                    : null,
                  color: BabyTheme.primary.withOpacity(0.1),
                ),
                child: memory.mediaUrl == null 
                  ? Center(child: Text(memory.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))
                  : null,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExportButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Eksportimi në PDF do të jetë i disponueshëm së shpejti!')),
        );
      },
      icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
      label: const Text('EKSPORTONI NË PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
