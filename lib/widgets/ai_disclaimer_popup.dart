import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class AiDisclaimerPopup extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const AiDisclaimerPopup({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<AiDisclaimerPopup> createState() => _AiDisclaimerPopupState();
}

class _AiDisclaimerPopupState extends State<AiDisclaimerPopup> {
  bool _isAgreed = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Gradient & Icon
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.15),
                      AppTheme.accentColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [AppTheme.softShadow],
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 36,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  children: [
                    const Text(
                      "Njoftim për Asistentin AI",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Ky asistent AI ofron vetëm informacion dhe përmbajtje edukative.\n\nPërgjigjet e AI mund të mos jenë gjithmonë të sakta dhe nuk duhet të konsiderohen si këshilla, diagnozë apo trajtim mjekësor.\n\nMos u mbështetni te përgjigjet e AI për emergjenca ose vendime të rëndësishme shëndetësore. Gjithmonë konsultohuni me një profesionist të kualifikuar shëndetësor.\n\nDuke vazhduar, ju pranoni të përdorni asistentin AI me përgjegjësi dhe të respektoni rregullat e komunitetit.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppTheme.textSecondary.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Checkbox
                    InkWell(
                      onTap: () => setState(() => _isAgreed = !_isAgreed),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: _isAgreed ? AppTheme.primaryColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: _isAgreed ? AppTheme.primaryColor : AppTheme.textTertiary.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: _isAgreed 
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                "E kuptoj dhe pajtohem",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Primary Action
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isAgreed ? widget.onAccept : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.3),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "Vazhdo",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Secondary Action
                    TextButton(
                      onPressed: widget.onDecline,
                      child: const Text(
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
              ),
              
              // Footer Links
              Container(
                padding: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FooterLink(label: "Kushtet e Përdorimit", onTap: () {}),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text("•", style: TextStyle(color: AppTheme.textTertiary.withOpacity(0.5))),
                    ),
                    _FooterLink(label: "Politika e Privatësisë", onTap: () {}),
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

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppTheme.textTertiary,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
