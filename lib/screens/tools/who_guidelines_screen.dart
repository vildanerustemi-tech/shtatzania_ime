import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/models/who_guideline.dart';
import 'package:shtatzania_ime_new/screens/tools/who_guideline_detail_screen.dart';

class WhoGuidelinesScreen extends StatefulWidget {
  const WhoGuidelinesScreen({super.key});

  @override
  State<WhoGuidelinesScreen> createState() => _WhoGuidelinesScreenState();
}

class _WhoGuidelinesScreenState extends State<WhoGuidelinesScreen> {
  String _selectedCategory = 'Të gjitha';
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<String> _categories = [
    'Të gjitha',
    'Ushqyerja',
    'Aktiviteti Fizik',
    'Kujdesi Klinik',
    'Shëndeti Mendor',
    'Stili i Jetesës'
  ];

  // Mock data for demonstration - in production this comes from Isar/Riverpod
  final List<WhoGuideline> _mockGuidelines = [
    WhoGuideline(
      category: 'Ushqyerja',
      titleSq: 'Shtimi i acidit folik',
      titleEn: 'Folic acid supplementation',
      contentSq: 'Të gjitha gratë duhet të marrin 400 µg acid folik çdo ditë për të parandaluar defektet e tubit neural. Ky rekomandim është veçanërisht i rëndësishëm në tremujorin e parë të shtatzënisë.',
      contentEn: 'All women should take 400 µg of folic acid daily...',
      importance: GuidelineImportance.critical,
      tags: ['trimester_1', 'ushqyerja', 'suplemente'],
      lastUpdated: DateTime.now(),
      estimatedReadTime: 3,
      recommendationsSq: [
        'Merrni 400 µg acid folik çdo ditë.',
        'Filloni marrjen të paktën 1 muaj para konceptimit.',
        'Vazhdoni marrjen gjatë gjithë tremujorit të parë.',
        'Konsultohuni me mjekun për doza më të larta nëse keni pasur histori me NTD.'
      ],
    ),
    WhoGuideline(
      category: 'Kujdesi Klinik',
      titleSq: 'Vizitat Antenatale',
      titleEn: 'Antenatal Care Visits',
      contentSq: 'OBSH rekomandon të paktën 8 kontakte me ofruesit e kujdesit shëndetësor për të reduktuar vdekshmërinë perinatale dhe për të përmirësuar përvojën e grave.',
      contentEn: 'WHO recommends at least 8 contacts with healthcare providers...',
      importance: GuidelineImportance.high,
      tags: ['kontrolle', 'klinik', 'vizita'],
      lastUpdated: DateTime.now(),
      estimatedReadTime: 5,
      recommendationsSq: [
        'Kontakti i parë duhet të ndodhë brenda 12 javëve të para.',
        'Vizitat duhet të jenë të planifikuara rregullisht gjatë gjithë shtatzënisë.',
        'Çdo vizitë duhet të përfshijë vlerësimin e rrezikut dhe këshillimin.'
      ],
    ),
    WhoGuideline(
      category: 'Aktiviteti Fizik',
      titleSq: 'Ushtrimet gjatë shtatzënisë',
      titleEn: 'Exercise during pregnancy',
      contentSq: 'Aktiviteti fizik i rregullt ndihmon në reduktimin e rrezikut të diabetit gestacional dhe preeklampsisë. Gratë pa kundërindikacione mjekësore duhet të jenë aktive.',
      contentEn: 'Regular physical activity helps reduce the risk of diabetes...',
      importance: GuidelineImportance.medium,
      tags: ['aktivitet', 'fizik', 'shëndeti'],
      lastUpdated: DateTime.now(),
      estimatedReadTime: 4,
      recommendationsSq: [
        'Synoni për 150 minuta aktivitet aerobik me intensitet mesatar në javë.',
        'Përfshini ushtrime të lehta forcuese.',
        'Evitoni aktivitetet që rrezikojnë rrëzimin ose goditjet në bark.'
      ],
    ),
  ];

  List<WhoGuideline> get _filteredGuidelines {
    return _mockGuidelines.where((g) {
      final matchesCategory = _selectedCategory == 'Të gjitha' || g.category == _selectedCategory;
      final matchesSearch = g.titleSq.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildHeroBanner()),
          SliverToBoxAdapter(child: _buildCategoryFilters()),
          if (_filteredGuidelines.isEmpty)
            SliverFillRemaining(child: _buildEmptyState())
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildGuidelineCard(_filteredGuidelines[index]),
                  childCount: _filteredGuidelines.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomSheet: _buildPersistentDisclaimer(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.backgroundColor,
      surfaceTintColor: Colors.transparent,
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Kërko udhëzime...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.textTertiary),
                ),
                onChanged: (val) => setState(() {}),
              )
            : const Text(
                "Udhëzimet e OBSH",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search_rounded, color: AppTheme.textSecondary),
          onPressed: () => setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) _searchController.clear();
          }),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Për ty sot",
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Informacione Zyrtare",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "“Shëndeti juaj dhe i bebes është prioriteti ynë kryesor. Ndiqni këshillat zyrtare të OBSH për një shtatzëni të sigurt.”",
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              backgroundColor: Colors.white,
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: isSelected ? AppTheme.primaryColor : AppTheme.backgroundColor, width: 1),
              elevation: isSelected ? 4 : 0,
              pressElevation: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGuidelineCard(WhoGuideline guideline) {
    Color catColor;
    switch (guideline.category) {
      case 'Ushqyerja': catColor = const Color(0xFF6BCB77); break;
      case 'Aktiviteti Fizik': catColor = const Color(0xFF4D96FF); break;
      case 'Kujdesi Klinik': catColor = const Color(0xFFFF6B6B); break;
      case 'Shëndeti Mendor': catColor = const Color(0xFF9B72AA); break;
      default: catColor = AppTheme.primaryColor;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.softCardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WhoGuidelineDetailScreen(
                  guideline: guideline,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: catColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        guideline.category,
                        style: TextStyle(color: catColor, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: AppTheme.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          "${guideline.estimatedReadTime} min",
                          style: TextStyle(color: AppTheme.textTertiary, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  guideline.titleSq,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  guideline.contentSq,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 12,
                          backgroundColor: AppTheme.backgroundColor,
                          child: Icon(Icons.check_circle_rounded, size: 14, color: AppTheme.primaryColor),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Rekomanduar nga OBSH",
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    if (guideline.importance == GuidelineImportance.critical)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          "KRITIKE",
                          style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded, size: 64, color: AppTheme.primaryColor.withOpacity(0.3)),
          ),
          const SizedBox(height: 24),
          const Text(
            "Asnjë rezultat",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            "Provoni të kërkoni me fjalë të tjera.",
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPersistentDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(top: BorderSide(color: AppTheme.backgroundColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.textTertiary),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Ky informacion shërben vetëm për qëllime edukative dhe nuk zëvendëson këshillën mjekësore.",
              style: TextStyle(fontSize: 10, color: AppTheme.textTertiary, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
