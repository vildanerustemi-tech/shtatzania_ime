import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/premium_certificate_viewer.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'story_generator_screen.dart';

class MilestoneCertificatesScreen extends StatefulWidget {
  const MilestoneCertificatesScreen({super.key});

  @override
  State<MilestoneCertificatesScreen> createState() => _MilestoneCertificatesScreenState();
}

class _MilestoneCertificatesScreenState extends State<MilestoneCertificatesScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final AdService _adService = AdService();

  // Custom field states
  String _birthDate = DateFormat('dd/MM/yyyy').format(DateTime.now());
  String _birthTime = '';
  String _weight = '';
  String _height = '';
  String _gender = '';
  
  String _toothDate = DateFormat('dd/MM/yyyy').format(DateTime.now());
  String _toothAge = '';
  String _toothMessage = 'Dhëmbi i parë sapo u shfaq!';

  final List<Map<String, String>> _certificates = const [
    {'title': 'Certifikata e Lindjes', 'desc': 'Mirë se erdhe në botë, vogëlush!', 'category': 'certificate', 'type': 'birth'},
    {'title': 'Dhëmbi i Parë', 'desc': 'Një buzëqeshje e re po ndriçon!', 'category': 'certificate', 'type': 'tooth'},
    {'title': '1 Muaj', 'desc': 'Zbulimet e para dhe netët pa gjumë.', 'category': 'certificate'},
    {'title': '3 Muaj', 'desc': 'Buzëqeshjet që na ndriçojnë ditën.', 'category': 'certificate'},
    {'title': '6 Muaj', 'desc': 'Gjysmë viti plot gëzim dhe hapa të vegjël.', 'category': 'certificate'},
    {'title': '1 Vit', 'desc': 'Ditëlindja e parë! Një vit plot dashuri.', 'category': 'certificate'},
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
        builder: (context, userSnapshot) {
          String babyName = 'Bebi';
          if (userSnapshot.hasData && userSnapshot.data!.exists) {
            final data = userSnapshot.data!.data() as Map<String, dynamic>;
            babyName = data['babyName'] ?? 'Bebi';
          }

          return Scaffold(
            backgroundColor: BabyTheme.background,
            appBar: AppBar(
              title: const Text('Certifikatat e Arritjeve'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: GridView.builder(
              padding: const EdgeInsets.all(24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: _certificates.length,
              itemBuilder: (context, index) {
                final cert = _certificates[index];
                return Hero(
                  tag: 'cert_$index',
                  child: PremiumCard(
                    onTap: () => _showPreview(context, cert, babyName),
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [BabyTheme.primary.withOpacity(0.2), BabyTheme.accent.withOpacity(0.2)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            child: Icon(
                              cert['type'] == 'birth' ? Icons.child_care_rounded : 
                              cert['type'] == 'tooth' ? Icons.sentiment_very_satisfied_rounded :
                              Icons.workspace_premium_rounded, 
                              size: 60, 
                              color: BabyTheme.primary
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(cert['title']!, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16), textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Text(cert['desc']!, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: BabyTheme.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }
      ),
    );
  }

  void _showPreview(BuildContext context, Map<String, String> cert, String babyName) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (cert['type'] != null) _buildInputSection(cert, setModalState),
                    const SizedBox(height: 16),
                    // Responsive Preview (Matching Basic Certificate logic)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double width = constraints.maxWidth;
                        return Container(
                          width: width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: BabyTheme.premiumShadow,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: PremiumCertificateViewer(
                              babyName: babyName,
                              cert: cert,
                              birthDate: _birthDate,
                              birthTime: _birthTime,
                              weight: _weight,
                              height: _height,
                              gender: _gender,
                              toothDate: _toothDate,
                              toothAge: _toothAge,
                              toothMessage: _toothMessage,
                            ),
                          ),
                        );
                      }
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _handleExport(true, cert, babyName),
                            icon: const Icon(Icons.download_rounded, color: BabyTheme.primary),
                            label: const Text('Ruaj', style: TextStyle(color: BabyTheme.primary, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(0, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: BabyTheme.primary)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _handleExport(false, cert, babyName),
                            icon: const Icon(Icons.share_rounded, color: BabyTheme.primary),
                            label: const Text('Shpërndaj', style: TextStyle(color: BabyTheme.primary, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(0, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: BabyTheme.primary)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        String extraInfo = '';
                        if (cert['type'] == 'birth') {
                          extraInfo = 'Lindur më $_birthDate në orën $_birthTime, pesha $_weight, gjatësia $_height. $_gender';
                        } else if (cert['type'] == 'tooth') {
                          extraInfo = 'Dhëmbi i parë doli më $_toothDate. Mosha: $_toothAge. Mesazhi: $_toothMessage';
                        }
                        
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StoryGeneratorScreen(
                              title: cert['title']!,
                              category: 'certificate',
                              babyName: babyName,
                              date: DateTime.now(),
                              extraInfo: extraInfo,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                      label: const Text('KRIJO STORY PREMIUM', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BabyTheme.primary,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Mbyll', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildInputSection(Map<String, String> cert, StateSetter setModalState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PLOTËSO DETAJET', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: BabyTheme.primary, letterSpacing: 1.2)),
          const SizedBox(height: 16),
          if (cert['type'] == 'birth') ...[
            _buildTextField('Data e Lindjes', _birthDate, (v) => setModalState(() => _birthDate = v)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField('Ora', _birthTime, (v) => setModalState(() => _birthTime = v))),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Pesha (kg)', _weight, (v) => setModalState(() => _weight = v))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField('Gjatësia (cm)', _height, (v) => setModalState(() => _height = v))),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Gjinia', _gender, (v) => setModalState(() => _gender = v))),
              ],
            ),
          ] else if (cert['type'] == 'tooth') ...[
            _buildTextField('Data e Dhëmbit', _toothDate, (v) => setModalState(() => _toothDate = v)),
            const SizedBox(height: 12),
            _buildTextField('Mosha e bebit', _toothAge, (v) => setModalState(() => _toothAge = v)),
            const SizedBox(height: 12),
            _buildTextField('Mesazhi', _toothMessage, (v) => setModalState(() => _toothMessage = v)),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String value, Function(String) onChanged) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: BabyTheme.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary),
      ),
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _handleExport(bool isSaveOnly, Map<String, String> cert, String babyName) async {
    _adService.showRewardedAd(onRewardEarned: () async {
      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final Uint8List? imageBytes = await _screenshotController.captureFromWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1080, 1920),
              devicePixelRatio: 1.0,
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: PremiumCertificateViewer(
                babyName: babyName,
                cert: cert,
                birthDate: _birthDate,
                birthTime: _birthTime,
                weight: _weight,
                height: _height,
                gender: _gender,
                toothDate: _toothDate,
                toothAge: _toothAge,
                toothMessage: _toothMessage,
              ),
            ),
          ),
          pixelRatio: 1.0,
        );

        if (mounted) Navigator.pop(context);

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
                  const SnackBar(content: Text('Certifikata u ruajt me sukses në galeri!')),
                );
              }
            } catch (galError) {
              debugPrint("GAL ERROR (iOS/Android): $galError");
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Nuk u ruajt: Ju lutem jepni leje për galerine.')),
                );
              }
            }
          } else {
            final box = context.findRenderObject() as RenderBox?;
            await Share.shareXFiles(
              [XFile(path)], 
              text: 'Certifikata ime e arritjeve! 🎓 #ShtatzaniaIme',
              subject: 'Certifikata e Arritjeve - ${cert['title']}',
              sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
            );
          }
        }
      } catch (e) {
        debugPrint("EXPORT ERROR: $e");
        if (mounted) {
          if (Navigator.canPop(context)) Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gabim teknik gjatë eksportimit.')),
          );
        }
      }
    });
  }
}
