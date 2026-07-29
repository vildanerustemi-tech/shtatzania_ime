import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:shtatzania_ime_new/widgets/premium_certificate_viewer.dart';
import 'package:shtatzania_ime_new/widgets/premium_certificate_widgets.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'story_generator_screen.dart';

class CertificatePreviewScreen extends StatefulWidget {
  final Map<String, String> cert;
  final String babyName;
  final String heroTag;
  final String birthDate;
  final String birthTime;
  final String weight;
  final String height;
  final String gender;
  final String toothDate;
  final String toothAge;
  final String toothMessage;

  const CertificatePreviewScreen({
    super.key,
    required this.cert,
    required this.babyName,
    required this.heroTag,
    this.birthDate = '',
    this.birthTime = '',
    this.weight = '',
    this.height = '',
    this.gender = '',
    this.toothDate = '',
    this.toothAge = '',
    this.toothMessage = '',
  });

  @override
  State<CertificatePreviewScreen> createState() => _CertificatePreviewScreenState();
}

class _CertificatePreviewScreenState extends State<CertificatePreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final AdService _adService = AdService();
  bool _isExporting = false;

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kGold = Color(0xFFD4AF37);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: kTextDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Kujtim Premium',
          style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // Hero Certificate Showcase
                Center(
                  child: Hero(
                    tag: widget.heroTag,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 500),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: kGold.withOpacity(0.2),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: PremiumCertificateViewer(
                          babyName: widget.babyName,
                          cert: widget.cert,
                          birthDate: widget.birthDate,
                          birthTime: widget.birthTime,
                          weight: widget.weight,
                          height: widget.height,
                          gender: widget.gender,
                          toothDate: widget.toothDate,
                          toothAge: widget.toothAge,
                          toothMessage: widget.toothMessage,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                
                // Emotional Text
                const Text(
                  'Një moment i çmuar për t\'u ruajtur përgjithmonë.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: kTextGrey,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: CertificateActionButton(
                        icon: Icons.download_rounded,
                        label: 'RUAJ',
                        onTap: () => _handleExport(true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CertificateActionButton(
                        icon: Icons.share_rounded,
                        label: 'SHPËRNDAJ',
                        onTap: () => _handleExport(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CertificateActionButton(
                  icon: Icons.auto_awesome_rounded,
                  label: 'KRIJO STORY PREMIUM ✨',
                  isPrimary: true,
                  onTap: () {
                    String extraInfo = '';
                    if (widget.cert['type'] == 'birth') {
                      extraInfo = 'Lindur më ${widget.birthDate} në orën ${widget.birthTime}, pesha ${widget.weight}, gjatësia ${widget.height}. ${widget.gender}';
                    } else if (widget.cert['type'] == 'tooth') {
                      extraInfo = 'Dhëmbi i parë doli më ${widget.toothDate}. Mosha: ${widget.toothAge}. Mesazhi: ${widget.toothMessage}';
                    }
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StoryGeneratorScreen(
                          title: widget.cert['title']!,
                          category: 'certificate',
                          babyName: widget.babyName,
                          date: DateTime.now(),
                          extraInfo: extraInfo,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
          if (_isExporting)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: kPrimary),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleExport(bool isSaveOnly) async {
    _adService.showRewardedAd(onRewardEarned: () async {
      if (!mounted) return;
      
      setState(() => _isExporting = true);

      try {
        final Uint8List? imageBytes = await _screenshotController.captureFromWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1080, 1920),
              devicePixelRatio: 1.0,
              padding: EdgeInsets.zero,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: PremiumCertificateViewer(
                babyName: widget.babyName,
                cert: widget.cert,
                birthDate: widget.birthDate,
                birthTime: widget.birthTime,
                weight: widget.weight,
                height: widget.height,
                gender: widget.gender,
                toothDate: widget.toothDate,
                toothAge: widget.toothAge,
                toothMessage: widget.toothMessage,
              ),
            ),
          ),
          pixelRatio: 1.0,
        );

        if (imageBytes != null) {
          final directory = await getTemporaryDirectory();
          final path = '${directory.path}/certifikata_${DateTime.now().millisecondsSinceEpoch}.png';
          final imageFile = File(path);
          await imageFile.writeAsBytes(imageBytes);

          if (isSaveOnly) {
            try {
              await Gal.putImage(path);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Certifikata u ruajt me sukses në galeri! ✨'),
                    backgroundColor: const Color(0xFF4CAF50),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                );
              }
            } catch (galError) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nuk u ruajt: Ju lutem jepni leje për galerine.')),
                );
              }
            }
          } else {
            final box = context.findRenderObject() as RenderBox?;
            await Share.shareXFiles(
              [XFile(path)], 
              text: 'Certifikata ime e arritjeve! 🎓 #ShtatzaniaIme',
              subject: 'Certifikata e Arritjeve - ${widget.cert['title']}',
              sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gabim teknik gjatë eksportimit.')),
          );
        }
      } finally {
        if (mounted) setState(() => _isExporting = false);
      }
    });
  }
}
