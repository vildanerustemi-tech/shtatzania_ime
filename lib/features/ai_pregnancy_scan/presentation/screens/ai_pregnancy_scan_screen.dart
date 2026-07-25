import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/ai_scan_controller.dart';
import 'scan_result_screen.dart';
import 'scan_history_screen.dart';

class AIPregnancyScanScreen extends StatefulWidget {
  final int currentWeek;

  const AIPregnancyScanScreen({super.key, required this.currentWeek});

  @override
  State<AIPregnancyScanScreen> createState() => _AIPregnancyScanScreenState();
}

class _AIPregnancyScanScreenState extends State<AIPregnancyScanScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      _processFile(File(image.path));
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      _processFile(File(result.files.single.path!));
    }
  }

  Future<void> _processFile(File file) async {
    final controller = context.read<AIScanController>();
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) return;

    File finalFile = file;
    final extension = file.path.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png'].contains(extension)) {
      final dir = await path_provider.getTemporaryDirectory();
      final targetPath = '${dir.absolute.path}/temp_compressed.jpg';
      
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70,
      );

      if (compressedFile != null) {
        finalFile = File(compressedFile.path);
      }
    }

    final result = await controller.scanDocument(
      file: finalFile,
      pregnancyWeek: widget.currentWeek,
      userId: userId,
      language: 'sq', // Default to Albanian
    );

    if (result != null && mounted) {
      // Show Interstitial Ad after completed action
      AdService().showInterstitialAd();
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanResultScreen(scan: result),
        ),
      );
    } else if (controller.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gabim: ${controller.error}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiPregnancyScan),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScanHistoryScreen()),
            ),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Consumer<AIScanController>(
        builder: (context, controller, child) {
          if (controller.isAnalyzing) {
            return _buildLoadingState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(l10n),
                const SizedBox(height: 32),
                _buildUploadSection(),
                const SizedBox(height: 48),
                _buildDisclaimer(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiPregnancyScan,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: BabyTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Kuptoni raportet tuaja të shtatzënisë me ndihmën e AI',
          style: TextStyle(
            fontSize: 16,
            color: BabyTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      children: [
        _buildUploadCard(
          title: 'Kamera',
          subtitle: 'Bëni një foto të raportit',
          icon: Icons.camera_alt_rounded,
          onTap: () => _pickImage(ImageSource.camera),
          color: Colors.blue,
        ),
        const SizedBox(height: 16),
        _buildUploadCard(
          title: 'Galeria',
          subtitle: 'Zgjidhni një foto ekzistuese',
          icon: Icons.photo_library_rounded,
          onTap: () => _pickImage(ImageSource.gallery),
          color: Colors.purple,
        ),
        const SizedBox(height: 16),
        _buildUploadCard(
          title: 'Dokument PDF',
          subtitle: 'Ngarkoni raportin në PDF',
          icon: Icons.picture_as_pdf_rounded,
          onTap: _pickFile,
          color: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return PremiumCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: BabyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: BabyTheme.primary),
          const SizedBox(height: 24),
          const Text(
            'AI po analizon raportin tuaj...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BabyTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kjo mund të zgjasë deri në 1 minutë',
            style: TextStyle(color: BabyTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.orange.shade50,
      child: const Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.orange),
              SizedBox(width: 12),
              Text(
                'E RËNDËSISHME',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Ky asistent AI shërben vetëm për qëllime edukative. Ai nuk zëvendëson mjekun tuaj. Asnjëherë mos merrni vendime mjekësore bazuar vetëm në këtë analizë. Në rast urgjence, kontaktoni menjëherë mjekun tuaj.',
            style: TextStyle(fontSize: 13, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
