import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';

class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  State<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> with TickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  String? _analysisResult;
  late AnimationController _scannerController;

  // Colors from palette
  static const kWhite = Colors.white;
  static const kVeryLightPink = Color(0xFFFFF7FA);
  static const kSoftRose = Color(0xFFF8DCE8);
  static const kAccentPink = Color(0xFFFF5F9E);
  static const kSuccessGreen = Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    _scannerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onScan(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 70);
    if (pickedFile == null) return;

    setState(() {
      _image = File(pickedFile.path);
      _analysisResult = null;
    });

    final result = await context.read<NutritionController>().analyzeFood(_image!, 'sq');
    setState(() {
      _analysisResult = result;
    });

    if (result != null) {
      AdService().showInterstitialAd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kAccentPink,
          primary: kAccentPink,
          surface: kWhite,
        ),
      ),
      child: Scaffold(
        backgroundColor: kVeryLightPink,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Skano Ushqimin',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 26,
              letterSpacing: -1,
            ),
          ),
          centerTitle: false,
        ),
        body: Consumer<NutritionController>(
          builder: (context, controller, child) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageCard(controller.isLoading),
                  const SizedBox(height: 24),
                  if (_analysisResult == null && !controller.isLoading) _buildActionButtons(),
                  if (controller.isLoading) _buildLoadingState(),
                  if (_analysisResult != null && !controller.isLoading) _buildResults(),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFoodInfoCard(),
        const SizedBox(height: 20),
        _buildNutritionSummary(),
        const SizedBox(height: 20),
        _buildHealthyStatusCard(),
        const SizedBox(height: 24),
        _buildAiAnalysisSection(),
        const SizedBox(height: 32),
        _buildResetButton(),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildImageCard(bool isLoading) {
    return Container(
      height: 320,
      width: double.infinity,
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: kAccentPink.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            if (_image != null)
              Image.file(_image!, width: double.infinity, height: double.infinity, fit: BoxFit.cover)
            else
              Container(
                color: kWhite,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: kVeryLightPink, shape: BoxShape.circle),
                        child: Icon(Icons.camera_enhance_rounded, size: 48, color: kAccentPink.withOpacity(0.4)),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Foto ushqimin tuaj',
                        style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            if (isLoading || (_image != null && _analysisResult == null)) _buildScannerOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Stack(
      children: [
        const Positioned(top: 25, left: 25, child: _ScannerCorner(quarter: 0)),
        const Positioned(top: 25, right: 25, child: _ScannerCorner(quarter: 1)),
        const Positioned(bottom: 25, right: 25, child: _ScannerCorner(quarter: 2)),
        const Positioned(bottom: 25, left: 25, child: _ScannerCorner(quarter: 3)),
        
        AnimatedBuilder(
          animation: _scannerController,
          builder: (context, child) {
            return Positioned(
              top: 40 + (_scannerController.value * 240),
              left: 40,
              right: 40,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(color: kAccentPink.withOpacity(0.6), blurRadius: 15, spreadRadius: 2),
                  ],
                  gradient: LinearGradient(
                    colors: [kAccentPink.withOpacity(0), kAccentPink, kAccentPink.withOpacity(0)],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFoodInfoCard() {
    String foodName = _extractData(_analysisResult!, ['Emri:', 'Ushqimi:', 'Produkti:'], 'Ushqim i Analizuar');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            foodName,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: kSuccessGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: kSuccessGreen, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Analiza u përfundua',
                  style: TextStyle(color: kSuccessGreen.withOpacity(0.9), fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSummary() {
    String cal = _extractData(_analysisResult!, ['Kalori:', 'Energjia:'], '--');
    String pro = _extractData(_analysisResult!, ['Proteina:', 'Protein:'], '--');
    String fat = _extractData(_analysisResult!, ['Yndyrna:', 'Yndyra:'], '--');
    String fib = _extractData(_analysisResult!, ['Fibra:', 'Fibrat:'], '--');

    return Row(
      children: [
        _buildStatCard('🔥', 'Kalori', cal),
        const SizedBox(width: 12),
        _buildStatCard('🥩', 'Proteina', pro),
        const SizedBox(width: 12),
        _buildStatCard('🥑', 'Yndyrna', fat),
        const SizedBox(width: 12),
        _buildStatCard('🌾', 'Fibra', fib),
      ],
    );
  }

  Widget _buildStatCard(String icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600, fontSize: 11),
            ),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthyStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kSuccessGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: kSuccessGreen.withOpacity(0.1), width: 1),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_rounded, color: kSuccessGreen, size: 36),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zgjedhje e shëndetshme',
                  style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w900, fontSize: 17),
                ),
                SizedBox(height: 4),
                Text(
                  'Ky ushqim rekomandohet për një dietë të balancuar gjatë shtatzënisë.',
                  style: TextStyle(color: Color(0xFF2E7D32), fontSize: 13, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            'Analiza AI',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 24, offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _parseAiResponse(_analysisResult!),
          ),
        ),
      ],
    );
  }

  List<Widget> _parseAiResponse(String text) {
    String cleanText = text.replaceAll('**', '').replaceAll('*', '').trim();
    List<Widget> widgets = [];
    
    final List<Map<String, dynamic>> sectionsConfig = [
      {'title': 'Informacion Nutritional', 'icon': Icons.favorite_rounded, 'color': Colors.pink.shade300},
      {'title': 'Vitaminat', 'icon': Icons.eco_rounded, 'color': Colors.green.shade400},
      {'title': 'Mineralet', 'icon': Icons.diamond_rounded, 'color': Colors.amber.shade600},
      {'title': 'Përfitimet', 'icon': Icons.health_and_safety_rounded, 'color': Colors.orange.shade400},
      {'title': 'Kujdes gjatë shtatzënisë', 'icon': Icons.pregnant_woman_rounded, 'color': Colors.blue.shade400},
      {'title': 'Këshilla', 'icon': Icons.lightbulb_rounded, 'color': Colors.yellow.shade800},
    ];

    List<String> lines = cleanText.split('\n');
    String? currentTitle;
    List<String> currentItems = [];

    void addCurrentSection() {
      if (currentTitle != null) {
        var config = sectionsConfig.firstWhere((s) => currentTitle!.contains(s['title'] as String), orElse: () => sectionsConfig[0]);
        widgets.add(_buildSectionBlock(currentTitle!, currentItems, config['icon'] as IconData, config['color'] as Color));
        widgets.add(const SizedBox(height: 24));
      }
    }

    for (String line in lines) {
      String trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      bool isNewSection = false;
      for (var config in sectionsConfig) {
        if (trimmed.toLowerCase().contains(config['title'].toString().toLowerCase())) {
          addCurrentSection();
          currentTitle = config['title'] as String;
          currentItems = [];
          isNewSection = true;
          break;
        }
      }

      if (!isNewSection && currentTitle != null) {
        String item = trimmed.replaceFirst(RegExp(r'^[-•\d\.]+\s*'), '');
        if (item.isNotEmpty) currentItems.add(item);
      }
    }
    addCurrentSection();

    if (widgets.isEmpty) {
      widgets.add(Text(cleanText, style: const TextStyle(fontSize: 15, height: 1.6)));
    }

    return widgets;
  }

  Widget _buildSectionBlock(String title, List<String> items, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: color),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 48, bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color.withOpacity(0.4), shape: BoxShape.circle),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(fontSize: 14, height: 1.5, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _buildActionButton(
          onPressed: () => _onScan(ImageSource.camera),
          icon: Icons.camera_alt_rounded,
          label: 'FOTO USHQIMIN',
          isPrimary: true,
        ),
        const SizedBox(height: 16),
        _buildActionButton(
          onPressed: () => _onScan(ImageSource.gallery),
          icon: Icons.photo_library_rounded,
          label: 'NGARKO NGA GALERIA',
          isPrimary: false,
        ),
      ],
    );
  }

  Widget _buildActionButton({required VoidCallback onPressed, required IconData icon, required String label, required bool isPrimary}) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: isPrimary ? [
          BoxShadow(color: kAccentPink.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 8))
        ] : [],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: isPrimary ? kWhite : kAccentPink, size: 24),
        label: Text(
          label,
          style: TextStyle(
            color: isPrimary ? kWhite : kAccentPink,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? kAccentPink : kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: isPrimary ? BorderSide.none : const BorderSide(color: kSoftRose, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          const CircularProgressIndicator(color: kAccentPink, strokeWidth: 3),
          const SizedBox(height: 24),
          Text(
            'AI po analizon vlerat ushqimore...',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey.shade700, fontSize: 16),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return Center(
      child: TextButton.icon(
        onPressed: () => setState(() { _image = null; _analysisResult = null; }),
        icon: const Icon(Icons.refresh_rounded, color: kAccentPink),
        label: const Text(
          'SKANO NJË TJETËR',
          style: TextStyle(color: kAccentPink, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
        ),
      ),
    );
  }

  String _extractData(String text, List<String> keywords, String defaultValue) {
    String cleanText = text.replaceAll('**', '').replaceAll('*', '');
    for (var keyword in keywords) {
      if (cleanText.contains(keyword)) {
        try {
          int start = cleanText.indexOf(keyword) + keyword.length;
          int end = cleanText.indexOf('\n', start);
          if (end == -1) end = cleanText.length;
          String value = cleanText.substring(start, end).trim();
          if (value.isNotEmpty) return value;
        } catch (_) {}
      }
    }
    return defaultValue;
  }
}

class _ScannerCorner extends StatelessWidget {
  final int quarter;
  const _ScannerCorner({required this.quarter});

  @override
  Widget build(BuildContext context) {
    const double size = 32;
    const double thickness = 4;
    const Color color = Color(0xFFFF5F9E);

    return Container(
      width: size,
      height: size,
      child: Stack(
        children: [
          if (quarter == 0) ...[
            Positioned(top: 0, left: 0, child: Container(width: size, height: thickness, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
            Positioned(top: 0, left: 0, child: Container(width: thickness, height: size, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
          ],
          if (quarter == 1) ...[
            Positioned(top: 0, right: 0, child: Container(width: size, height: thickness, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
            Positioned(top: 0, right: 0, child: Container(width: thickness, height: size, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
          ],
          if (quarter == 2) ...[
            Positioned(bottom: 0, right: 0, child: Container(width: size, height: thickness, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
            Positioned(bottom: 0, right: 0, child: Container(width: thickness, height: size, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
          ],
          if (quarter == 3) ...[
            Positioned(bottom: 0, left: 0, child: Container(width: size, height: thickness, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
            Positioned(bottom: 0, left: 0, child: Container(width: thickness, height: size, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
          ],
        ],
      ),
    );
  }
}
