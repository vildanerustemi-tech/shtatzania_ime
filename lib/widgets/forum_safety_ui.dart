import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class CommunityGuidelinesPopup extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const CommunityGuidelinesPopup({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<CommunityGuidelinesPopup> createState() => _CommunityGuidelinesPopupState();
}

class _CommunityGuidelinesPopupState extends State<CommunityGuidelinesPopup> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Image/Icon
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.1),
                      AppTheme.accentColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [AppTheme.softShadow],
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  children: [
                    const Text(
                      "Rregullat e Komunitetit",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Për ta mbajtur komunitetin tonë të sigurt dhe me respekt, ju lutemi ndiqni rregullat. Ngacmimi, sjellja abuzive, keqinformimi dhe përmbajtja e papërshtatshme nuk lejohen.",
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: AppTheme.textSecondary.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    
                    // Rules Grid Preview
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _SmallSafetyIcon(icon: Icons.favorite_rounded, label: "Respekt"),
                        _SmallSafetyIcon(icon: Icons.security_rounded, label: "Siguri"),
                        _SmallSafetyIcon(icon: Icons.auto_awesome_rounded, label: "Mirësi"),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Checkbox Row
                    InkWell(
                      onTap: () => setState(() => _isChecked = !_isChecked),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: _isChecked ? AppTheme.primaryColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _isChecked ? AppTheme.primaryColor : AppTheme.textTertiary.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: _isChecked 
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                "Pajtohem me rregullat e komunitetit dhe sjelljen me respekt.",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Buttons
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isChecked ? widget.onAccept : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.3),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              "Pranoj",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: widget.onDecline,
                          child: Text(
                            "Anulo",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallSafetyIcon extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SmallSafetyIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppTheme.textTertiary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

/// A class containing premium safety icons styled for the forum
class ForumSafetyIcons {
  static Widget iconContainer({
    required IconData icon,
    Color? color,
    double size = 24,
    double padding = 10,
  }) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: (color ?? AppTheme.primaryColor).withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        color: color ?? AppTheme.primaryColor,
        size: size,
      ),
    );
  }

  // 1. Block User
  static Widget blockUser({double size = 24}) => iconContainer(
        icon: Icons.person_off_rounded,
        color: Colors.redAccent,
        size: size,
      );

  // 2. Report Content
  static Widget reportContent({double size = 24}) => iconContainer(
        icon: Icons.flag_rounded,
        color: Colors.amber[800],
        size: size,
      );

  // 3. Community Rules
  static Widget communityRules({double size = 24}) => iconContainer(
        icon: Icons.gavel_rounded,
        color: AppTheme.primaryColor,
        size: size,
      );

  // 4. Safe Community
  static Widget safeCommunity({double size = 24}) => iconContainer(
        icon: Icons.health_and_safety_rounded,
        color: const Color(0xFF6BCB77), // Soft Safe Green
        size: size,
      );

  // 5. Privacy & Respect
  static Widget privacyRespect({double size = 24}) => iconContainer(
        icon: Icons.shield_rounded,
        color: const Color(0xFF4D96FF), // Soft Privacy Blue
        size: size,
      );
}
