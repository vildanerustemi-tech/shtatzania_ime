import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

enum StoryTemplate { softPink, babyBlue, minimalWhite, celebration }

class MilestoneStoryViewer extends StatelessWidget {
  final String babyName;
  final String milestoneTitle;
  final String aiStory;
  final DateTime date;
  final StoryTemplate template;
  final String category;

  const MilestoneStoryViewer({
    super.key,
    required this.babyName,
    required this.milestoneTitle,
    required this.aiStory,
    required this.date,
    required this.template,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    // Standardizing on 9:16 aspect ratio with internal scaling (Reference: Basic Certificate)
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 1080,
          height: 1920,
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: _getBackgroundDecoration(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildDecorativeShapes(),
                if (template == StoryTemplate.celebration) _buildConfettiOverlay(),
                
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 120),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(flex: 3),
                        
                        // Milestone Icon Badge
                        _buildIconBadge(),
                        
                        const Spacer(flex: 1),
                        
                        // Header Label
                        SizedBox(
                          height: 60,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Text(
                              _getHeaderLabel().toUpperCase(),
                              style: TextStyle(
                                color: _getTextColor().withOpacity(0.7),
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 14,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Milestone Title
                        SizedBox(
                          height: 220,
                          width: 900,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                milestoneTitle.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _getTextColor(),
                                  fontSize: 110,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -2,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const Spacer(flex: 1),
                        
                        // AI Story Section
                        Container(
                          constraints: const BoxConstraints(maxHeight: 600, maxWidth: 900),
                          child: GlassCard(
                            borderRadius: 60,
                            padding: const EdgeInsets.symmetric(horizontal: 70, vertical: 70),
                            opacity: template == StoryTemplate.minimalWhite ? 0.05 : 0.15,
                            blur: 35,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 760),
                                  child: Text(
                                    aiStory,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _getTextColor().withOpacity(0.95),
                                      fontSize: 48,
                                      fontWeight: FontWeight.w600,
                                      height: 1.6,
                                      fontStyle: FontStyle.italic,
                                      fontFamily: template == StoryTemplate.minimalWhite ? 'Georgia' : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const Spacer(flex: 1),
                        
                        _buildDivider(),
                        
                        const SizedBox(height: 70),
                        
                        // Baby Name
                        SizedBox(
                          height: 100,
                          width: 900,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                babyName,
                                style: TextStyle(
                                  color: _getTextColor(),
                                  fontSize: 84,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 10),
                        
                        // Date
                        SizedBox(
                          height: 60,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Text(
                              DateFormat('dd MMMM yyyy', 'sq').format(date),
                              style: TextStyle(
                                color: _getTextColor().withOpacity(0.7),
                                fontSize: 42,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        
                        const Spacer(flex: 4),
                      ],
                    ),
                  ),
                ),
                
                _buildAppBranding(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getHeaderLabel() {
    switch (template) {
      case StoryTemplate.celebration: return 'Sot Festojmë';
      case StoryTemplate.minimalWhite: return 'Moment i Bukur';
      default: return 'Arritje e Re';
    }
  }

  BoxDecoration _getBackgroundDecoration() {
    switch (template) {
      case StoryTemplate.softPink:
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFCE4EC), Color(0xFFF48FB1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      case StoryTemplate.babyBlue:
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE1F5FE), Color(0xFFB3E5FC), Color(0xFF90CAF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      case StoryTemplate.minimalWhite:
        return const BoxDecoration(color: Colors.white);
      case StoryTemplate.celebration:
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE082), Color(0xFFFFB74D), Color(0xFFF48FB1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
    }
  }

  Widget _buildDecorativeShapes() {
    return Stack(
      children: [
        Positioned(
          top: -200, left: -200,
          child: CircleAvatar(
            radius: 400,
            backgroundColor: template == StoryTemplate.minimalWhite ? BabyTheme.primary.withOpacity(0.05) : Colors.white.withOpacity(0.1),
          ),
        ),
        Positioned(
          bottom: 100, right: -150,
          child: Icon(
            Icons.favorite_rounded,
            size: 500,
            color: template == StoryTemplate.minimalWhite ? BabyTheme.primary.withOpacity(0.03) : Colors.white.withOpacity(0.06),
          ),
        ),
      ],
    );
  }

  Widget _buildConfettiOverlay() {
    return Stack(
      children: List.generate(50, (index) => Positioned(
        top: (index * 150) % 1800,
        left: (index * 95) % 1000,
        child: Opacity(
          opacity: 0.5,
          child: Icon(
            index % 3 == 0 ? Icons.star_rounded : index % 3 == 1 ? Icons.auto_awesome_rounded : Icons.favorite_rounded, 
            color: Colors.white, 
            size: (index % 5 + 1) * 25
          ),
        ),
      )),
    );
  }

  Widget _buildIconBadge() {
    return Container(
      padding: const EdgeInsets.all(55),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 50, offset: const Offset(0, 25)),
        ],
      ),
      child: Icon(
        _getCategoryIcon(category),
        size: 115,
        color: _getAccentColor(),
      ),
    );
  }

  Color _getAccentColor() {
    switch (template) {
      case StoryTemplate.softPink: return const Color(0xFFF48FB1);
      case StoryTemplate.babyBlue: return const Color(0xFF42A5F5);
      case StoryTemplate.minimalWhite: return BabyTheme.primary;
      case StoryTemplate.celebration: return Colors.orange;
    }
  }

  Color _getTextColor() {
    return template == StoryTemplate.minimalWhite ? BabyTheme.textPrimary : Colors.white;
  }

  Widget _buildDivider() {
    return Container(
      height: 8, width: 220,
      decoration: BoxDecoration(color: _getTextColor().withOpacity(0.3), borderRadius: BorderRadius.circular(4)),
    );
  }

  Widget _buildAppBranding() {
    return Positioned(
      bottom: 110, left: 0, right: 0,
      child: Column(
        children: [
          Icon(Icons.auto_awesome_rounded, color: _getTextColor().withOpacity(0.5), size: 60),
          const SizedBox(height: 30),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'SHTATZANIA IME',
              style: TextStyle(
                color: _getTextColor().withOpacity(0.8),
                fontSize: 38,
                fontWeight: FontWeight.w900,
                letterSpacing: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat) {
      case 'motor': return Icons.directions_run_rounded;
      case 'language': return Icons.forum_rounded;
      case 'social': return Icons.emoji_emotions_rounded;
      case 'cognitive': return Icons.psychology_rounded;
      case 'certificate': return Icons.workspace_premium_rounded;
      default: return Icons.auto_awesome_rounded;
    }
  }
}
