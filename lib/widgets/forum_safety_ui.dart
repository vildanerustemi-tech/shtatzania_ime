import 'package:flutter/material.dart';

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

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Image/Icon with Gradient
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      kPrimary.withOpacity(0.1),
                      kBackground,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: kWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: kPrimary.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 56,
                      color: kPrimary,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 36),
                child: Column(
                  children: [
                    const Text(
                      "Rregullat e Sigurisë",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: kTextDark,
                        letterSpacing: -0.8,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Për ta mbajtur komunitetin tonë të sigurt dhe të ngrohtë, ju lutemi ndiqni rregullat. Ngacmimi, sjellja abuzive dhe keqinformimi nuk lejohen.",
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: kTextGrey,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    
                    // Rules Grid Preview
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _SmallSafetyIcon(icon: Icons.favorite_rounded, label: "Respekt"),
                        _SmallSafetyIcon(icon: Icons.security_rounded, label: "Siguri"),
                        _SmallSafetyIcon(icon: Icons.auto_awesome_rounded, label: "Mirësi"),
                      ],
                    ),
                    
                    const SizedBox(height: 36),
                    
                    // Checkbox Row - Redesigned
                    InkWell(
                      onTap: () => setState(() => _isChecked = !_isChecked),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                        decoration: BoxDecoration(
                          color: kBackground.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: _isChecked ? kPrimary : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _isChecked ? kPrimary : kTextGrey.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: _isChecked 
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                "Pajtohem me rregullat e komunitetit tonë.",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: kTextDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 36),
                    
                    // Buttons
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: ElevatedButton(
                        onPressed: _isChecked ? widget.onAccept : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          disabledBackgroundColor: kPrimary.withOpacity(0.3),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text(
                          "VAZHDO",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.onDecline,
                      child: const Text(
                        "Anulo",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: kTextGrey,
                        ),
                      ),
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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFF5F9E).withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFFF5F9E), size: 22),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF6B7280),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class ForumSafetyIcons {
  static Widget iconContainer({
    required IconData icon,
    Color? color,
    double size = 24,
    double padding = 12,
  }) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: (color ?? const Color(0xFFFF5F9E)).withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(
        icon,
        color: color ?? const Color(0xFFFF5F9E),
        size: size,
      ),
    );
  }

  static Widget blockUser({double size = 24}) => iconContainer(
        icon: Icons.person_off_rounded,
        color: const Color(0xFFFF5252),
        size: size,
      );

  static Widget reportContent({double size = 24}) => iconContainer(
        icon: Icons.flag_rounded,
        color: const Color(0xFFFFB300),
        size: size,
      );

  static Widget communityRules({double size = 24}) => iconContainer(
        icon: Icons.gavel_rounded,
        color: const Color(0xFFFF5F9E),
        size: size,
      );

  static Widget safeCommunity({double size = 24}) => iconContainer(
        icon: Icons.health_and_safety_rounded,
        color: const Color(0xFF4CAF50),
        size: size,
      );

  static Widget privacyRespect({double size = 24}) => iconContainer(
        icon: Icons.shield_rounded,
        color: const Color(0xFF2196F3),
        size: size,
      );
}
