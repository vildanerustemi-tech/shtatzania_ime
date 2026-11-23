import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MemoryBookScreen extends StatefulWidget {
  const MemoryBookScreen({super.key});

  @override
  State<MemoryBookScreen> createState() => _MemoryBookScreenState();
}

class _MemoryBookScreenState extends State<MemoryBookScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  String _tr(BuildContext context, String sq, String en) {
    final l10n = AppLocalizations.of(context);
    return l10n!.localeName == 'en' ? en : sq;
  }

  String _categoryName(BuildContext context, String category) {
    switch (category) {
      case 'custom':
        return _tr(context, 'Tjetër', 'Other');
      case 'smile':
        return _tr(context, 'Buzëqeshja', 'Smile');
      case 'tooth':
        return _tr(context, 'Dhëmbi', 'Tooth');
      case 'steps':
        return _tr(context, 'Hapat', 'Steps');
      case 'words':
        return _tr(context, 'Fjalët', 'Words');
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(_tr(context, 'Libri i Kujtimeve', 'Memory Book')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: StreamBuilder<List<MemoryEntry>>(
          stream: _service.getMemories(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final memories = snapshot.data ?? [];

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16,
                    ),
                    child: Column(
                      children: [
                        _buildHeroCard(),
                        const SizedBox(height: 32),
                        SectionHeader(
                          title: _tr(
                            context,
                            'Kronologjia e Kujtimeve',
                            'Memory Timeline',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (memories.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final memory = memories[index];
                        return _buildMemoryCard(memory);
                      }, childCount: memories.length),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddMemorySheet,
          backgroundColor: BabyTheme.primary,
          label: Text(
            _tr(context, 'Shto Kujtim', 'Add Memory'),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BabyTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: BabyTheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr(context, 'Dritarja e Kujtimeve', 'Memory Moments'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text(
                  _tr(
                    context,
                    'Ruani çdo moment të çmuar të rritjes së bebes suaj.',
                    'Save every precious moment of your baby’s growth.',
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: BabyTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _shareMemory(MemoryEntry memory) {
    final date = DateFormat('dd MMMM yyyy').format(memory.date);

    final text = [
      memory.title,
      date,
      if (memory.description.trim().isNotEmpty) memory.description,
      if (memory.imageUrl != null && memory.imageUrl!.isNotEmpty)
        memory.imageUrl!,
    ].join('\n\n');

    Share.share(text);
  }

  Widget _buildMemoryCard(MemoryEntry memory) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: PremiumCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (memory.imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: CachedNetworkImage(
                  imageUrl: memory.imageUrl!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const PremiumSkeleton(
                    height: 250,
                    width: double.infinity,
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat(
                          'dd MMMM yyyy',
                          Localizations.localeOf(context).languageCode,
                        ).format(memory.date),
                        style: const TextStyle(
                          color: BabyTheme.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      _buildCategoryChip(memory.category ?? 'custom'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    memory.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: BabyTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    memory.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: BabyTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.share_rounded,
                          size: 20,
                          color: BabyTheme.textSecondary,
                        ),
                        onPressed: () => _adService.showRewardedAd(
                          onRewardEarned: () => _shareMemory(memory),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _service.deleteMemory(memory.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String cat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: BabyTheme.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _categoryName(context, cat).toUpperCase(),
        style: const TextStyle(
          color: BabyTheme.accent,
          fontWeight: FontWeight.w900,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 100,
            color: Colors.grey.withOpacity(0.1),
          ),
          const SizedBox(height: 24),
          Text(
            _tr(
              context,
              'Filloni të shkruani historinë...',
              'Start writing your story...',
            ),
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showAddMemorySheet() {
    String title = '';
    String desc = '';
    String category = 'custom';
    File? image;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _tr(context, 'Kujtim i Ri', 'New Memory'),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 32),

              GestureDetector(
                onTap: () async {
                  final picked = await _picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (picked != null)
                    setModalState(() => image = File(picked.path));
                },
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200, width: 2),
                  ),
                  child: image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(image!, fit: BoxFit.cover),
                        )
                      : const Icon(
                          Icons.add_a_photo_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),
                ),
              ),
              const SizedBox(height: 24),

              TextField(
                decoration: InputDecoration(
                  labelText: _tr(context, 'Titulli i momentit', 'Moment title'),
                  prefixIcon: const Icon(Icons.title_rounded),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => title = v,
              ),
              const SizedBox(height: 16),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: _tr(context, 'Përshkrimi', 'Description'),
                  prefixIcon: const Icon(Icons.description_rounded),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => desc = v,
              ),
              const SizedBox(height: 24),

              SectionHeader(title: _tr(context, 'Kategoria', 'Category')),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['custom', 'smile', 'tooth', 'steps', 'words']
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_categoryName(context, c)),
                            selected: category == c,
                            onSelected: (v) =>
                                setModalState(() => category = c),
                            selectedColor: BabyTheme.primary,
                            labelStyle: TextStyle(
                              color: category == c
                                  ? Colors.white
                                  : BabyTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              const SizedBox(height: 40),
              if (_isUploading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: () async {
                    if (title.isNotEmpty) {
                      setState(() => _isUploading = true);
                      setModalState(() => _isUploading = true);

                      String? url;
                      if (image != null) {
                        url = await _service.uploadMemoryImage(image!);
                      }

                      await _service.addMemory(
                        MemoryEntry(
                          id: '',
                          title: title,
                          description: desc,
                          date: DateTime.now(),
                          imageUrl: url,
                          category: category,
                        ),
                      );

                      if (mounted) {
                        Navigator.pop(context);
                        _adService.showInterstitial(force: true);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyTheme.primary,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    _tr(context, 'Ruaj Kujtimin', 'Save Memory'),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: Colors.white,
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
