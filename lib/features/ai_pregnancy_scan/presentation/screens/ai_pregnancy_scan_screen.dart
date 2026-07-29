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

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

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
      AdService().showInterstitialAd();
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanResultScreen(scan: result),
        ),
      );
    } else if (controller.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gabim: ${controller.error}'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            l10n.aiPregnancyScan,
            style: const TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ScanHistoryScreen()),
                ),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.history_rounded, color: kPrimary, size: 24),
                ),
              ),
            ),
          ],
        ),
        body: Consumer<AIScanController>(
          builder: (context, controller, child) {
            if (controller.isAnalyzing) {
              return _buildLoadingState();
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('MËNYRAT E NGARKIMIT'),
                  const SizedBox(height: 16),
                  _buildUploadSection(),
                  const SizedBox(height: 48),
                  _buildHealthDisclaimer(),
                  const SizedBox(height: 60),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Interpretimi i Rezultateve',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 6),
        Text(
          'Ngarkoni analizat tuaja laboratorike për një shpjegim të detajuar nga AI.',
          style: TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      children: [
        _buildPremiumActionCard(
          title: 'Skano me Kamerë',
          subtitle: 'Bëni një foto raportit tuaj',
          icon: Icons.camera_alt_rounded,
          color: const Color(0xFF42A5F5),
          onTap: () => _pickImage(ImageSource.camera),
        ),
        const SizedBox(height: 16),
        _buildPremiumActionCard(
          title: 'Ngarko nga Galeria',
          subtitle: 'Zgjidhni imazhin e analizave',
          icon: Icons.photo_library_rounded,
          color: const Color(0xFF7E57C2),
          onTap: () => _pickImage(ImageSource.gallery),
        ),
        const SizedBox(height: 16),
        _buildPremiumActionCard(
          title: 'Dokument PDF',
          subtitle: 'Ngarkoni raportin në PDF',
          icon: Icons.picture_as_pdf_rounded,
          color: const Color(0xFFE57373),
          onTap: _pickFile,
        ),
      ],
    );
  }

  Widget _buildPremiumActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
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
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: kTextGrey),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: kWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10)),
              ],
            ),
            child: const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          ),
          const SizedBox(height: 40),
          const Text(
            'AI po analizon raportin...',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Kjo mund të zgjasë pak momente.\nJu lutem mos e mbyllni aplikacionin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: Colors.orange.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange.shade900, size: 24),
              const SizedBox(width: 12),
              Text(
                'UDHËZIM I RËNDËSISHËM',
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.orange.shade900, fontSize: 12, letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Ky interpretim ofrohet vetëm për qëllime edukative. Ai nuk zëvendëson këshillën mjekësore profesionale. Konsultohuni gjithmonë me mjekun tuaj për çdo rezultat laboratorik.',
            style: TextStyle(fontSize: 14, height: 1.6, color: Colors.orange.shade900, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
