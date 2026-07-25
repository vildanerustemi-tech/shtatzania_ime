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

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  String? _analysisResult;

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
      // Show Interstitial Ad after completed action
      AdService().showInterstitialAd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skano Ushqimin')),
      body: Consumer<NutritionController>(
        builder: (context, controller, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildImageContainer(),
                const SizedBox(height: 24),
                if (_analysisResult == null && !controller.isLoading) _buildActionButtons(),
                if (controller.isLoading) _buildLoadingState(),
                if (_analysisResult != null) _buildResultCard(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildImageContainer() {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200, width: 2),
      ),
      child: _image != null
          ? ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.file(_image!, fit: BoxFit.cover))
          : const Icon(Icons.fastfood_rounded, size: 80, color: Colors.grey),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () => _onScan(ImageSource.camera),
          icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
          label: const Text('FOTO USHQIMIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: BabyTheme.primary,
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _onScan(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_rounded),
          label: const Text('NGARKO NGA GALERIA'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Column(
      children: [
        SizedBox(height: 32),
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text('AI po analizon vlerat ushqimore...', style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildResultCard() {
    return Column(
      children: [
        const SectionHeader(title: 'Analiza AI'),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Text(
            _analysisResult!,
            style: const TextStyle(fontSize: 15, height: 1.6),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => setState(() { _image = null; _analysisResult = null; }),
          child: const Text('SKANO NJË TJETËR'),
        ),
      ],
    );
  }
}
