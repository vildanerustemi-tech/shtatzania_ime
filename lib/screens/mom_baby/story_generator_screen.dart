import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/milestone_story_viewer.dart';

class StoryGeneratorScreen extends StatefulWidget {
  final String title;
  final String category;
  final String babyName;
  final DateTime date;
  final String? existingAiStory;
  final String? extraInfo;
  final Function(String)? onStoryGenerated;

  const StoryGeneratorScreen({
    super.key,
    required this.title,
    required this.category,
    required this.babyName,
    required this.date,
    this.existingAiStory,
    this.extraInfo,
    this.onStoryGenerated,
  });

  @override
  State<StoryGeneratorScreen> createState() => _StoryGeneratorScreenState();
}

class _StoryGeneratorScreenState extends State<StoryGeneratorScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final AIService _aiService = AIService();
  final AdService _adService = AdService();
  final BabyTrackerService _babyService = BabyTrackerService();

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  StoryTemplate _selectedTemplate = StoryTemplate.softPink;
  String _aiStory = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStory();
  }

  Future<void> _loadStory() async {
    if (widget.existingAiStory != null && widget.existingAiStory!.isNotEmpty) {
      setState(() {
        _aiStory = widget.existingAiStory!;
        _isLoading = false;
      });
    } else {
      final story = await _aiService.generateMilestoneStory(
        widget.babyName,
        widget.title,
        extraInfo: widget.extraInfo,
      );

      if (widget.onStoryGenerated != null) {
        widget.onStoryGenerated!(story);
      }

      if (mounted) {
        setState(() {
          _aiStory = story;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveToFirestore() async {
    try {
      await _babyService.addMilestone(MilestoneEntry(
        id: '',
        title: widget.title,
        category: widget.category,
        date: widget.date,
        isCompleted: true,
        aiStory: _aiStory,
        notes: 'Template: ${_selectedTemplate.name}',
      ));
    } catch (e) {
      debugPrint("Error saving milestone: $e");
    }
  }

  Future<void> _handleExport(bool isSaveOnly) async {
    _adService.showRewardedAd(onRewardEarned: () async {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        await _saveToFirestore();

        // Optimized export for 9:16 Social Media standard (1080x1920)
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
              child: MilestoneStoryViewer(
                babyName: widget.babyName,
                milestoneTitle: widget.title,
                aiStory: _aiStory,
                date: widget.date,
                template: _selectedTemplate,
                category: widget.category,
              ),
            ),
          ),
          pixelRatio: 1.0, // 1080x1920 fixed size
          context: context,
        );

        if (mounted) Navigator.pop(context);

        if (imageBytes != null) {
          final directory = await getTemporaryDirectory();
          final path = '${directory.path}/story_${DateTime.now().millisecondsSinceEpoch}.png';
          final imageFile = File(path);
          await imageFile.writeAsBytes(imageBytes);

          if (isSaveOnly) {
            try {
              await Gal.putImage(path);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(_t('Story u ruajt me sukses në galeri!', 'Story saved to your gallery!')))
                );
              }
            } catch (e) {
              debugPrint("GAL ERROR: $e");
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(_t('Dështoi ruajtja: Kontrolloni lejet e galerisë.', 'Could not save: Check gallery permissions.')))
                );
              }
            }
          } else {
            final box = context.findRenderObject() as RenderBox?;
            await Share.shareXFiles(
              [XFile(path)],
              text: _t('Momenti ynë i veçantë! 🎉 #ShtatzaniaIme', 'Our special moment! 🎉 #ShtatzaniaIme'),
              sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
            );
          }
        }
      } catch (e) {
        debugPrint("EXPORT ERROR: $e");
        if (mounted) {
          if (Navigator.canPop(context)) Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Gabim teknik gjatë eksportimit.', 'A technical error occurred while exporting.'))));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(_t('Studio e Tregimeve', 'Story Studio')),
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
          actions: [
            if (!_isLoading)
              IconButton(
                onPressed: () => _handleExport(true),
                icon: const Icon(Icons.save_alt_rounded, color: BabyTheme.primary),
              ),
          ],
        ),
        body: _isLoading
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircularProgressIndicator(), const SizedBox(height: 24), Text(_t('AI po krijon një shënim emocional...', 'AI is creating a heartfelt story...'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))]))
            : Column(
          children: [
            Expanded(
              child: Center(
                child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Standard Story Ratio 9:16 for Preview
                      double availableWidth = constraints.maxWidth;
                      double availableHeight = constraints.maxHeight;

                      double width = availableWidth * 0.85;
                      double height = width * (1920 / 1080);

                      if (height > availableHeight * 0.9) {
                        height = availableHeight * 0.9;
                        width = height * (1080 / 1920);
                      }

                      return Container(
                        width: width,
                        height: height,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(width * 0.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(width * 0.1),
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: MilestoneStoryViewer(
                              babyName: widget.babyName,
                              milestoneTitle: widget.title,
                              aiStory: _aiStory,
                              date: widget.date,
                              template: _selectedTemplate,
                              category: widget.category,
                            ),
                          ),
                        ),
                      );
                    }
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 40),
      decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))]
      ),
      child: Column(
        children: [
          Text(_t('ZGJIDH STILIN', 'CHOOSE A STYLE'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.grey)),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(width: 24),
              _styleBtn(StoryTemplate.softPink, const Color(0xFFF48FB1), _t('Rozë', 'Pink')),
              _styleBtn(StoryTemplate.babyBlue, const Color(0xFF90CAF9), _t('Blu', 'Blue')),
              _styleBtn(StoryTemplate.minimalWhite, Colors.grey.shade400, _t('E bardhë', 'White')),
              _styleBtn(StoryTemplate.celebration, Colors.orangeAccent, _t('Festë', 'Party')),
              const SizedBox(width: 24),
            ]),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ElevatedButton.icon(
              onPressed: () => _handleExport(false),
              icon: const Icon(Icons.share_rounded, color: Colors.white),
              label: Text(_t('SHPËRNDA TREGIMIN', 'SHARE STORY'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              style: ElevatedButton.styleFrom(backgroundColor: BabyTheme.primary, minimumSize: const Size(double.infinity, 64), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _styleBtn(StoryTemplate t, Color c, String l) {
    bool sel = _selectedTemplate == t;
    return GestureDetector(
      onTap: () { setState(() => _selectedTemplate = t); _adService.showInterstitial(); },
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Column(children: [AnimatedContainer(duration: const Duration(milliseconds: 300), width: 48, height: 48, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: sel ? BabyTheme.primary : Colors.transparent, width: 3)), child: sel ? const Icon(Icons.check_rounded, color: Colors.white) : null), const SizedBox(height: 6), Text(l, style: TextStyle(fontSize: 10, fontWeight: sel ? FontWeight.w900 : FontWeight.w600, color: sel ? BabyTheme.textPrimary : Colors.grey))])),
    );
  }
}
