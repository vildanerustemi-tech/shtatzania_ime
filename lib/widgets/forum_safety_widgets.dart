import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class ForumConsentPopup extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const ForumConsentPopup({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<ForumConsentPopup> createState() => _ForumConsentPopupState();
}

class _ForumConsentPopupState extends State<ForumConsentPopup> {
  bool _isAccepted = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.gavel_rounded, size: 64, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 32),
            const Text(
              "Rregullat e Komunitetit",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              "Ky komunitet është një hapësirë e sigurt për ndarjen e përvojave. Për të vazhduar, duhet të pajtoheni me rregullat tona. Ngacmimet, gjuha abuzive, spam dhe informacioni i rremë nuk lejohen.",
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            
            // Checkbox
            InkWell(
              onTap: () => setState(() => _isAccepted = !_isAccepted),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isAccepted,
                      activeColor: AppTheme.primaryColor,
                      onChanged: (val) => setState(() => _isAccepted = val!),
                    ),
                    const Expanded(
                      child: Text(
                        "E pranoj dhe pajtohem me rregullat e komunitetit",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Buttons
            ElevatedButton(
              onPressed: _isAccepted ? widget.onAccept : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: AppTheme.primaryColor,
                disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.3),
              ),
              child: const Text("Vazhdo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: widget.onDecline,
              child: const Text("Anulo", style: TextStyle(color: AppTheme.textSecondary)),
            ),
            
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LinkButton(text: "Kushtet e Përdorimit", onTap: () {}),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text("•", style: TextStyle(color: AppTheme.textTertiary)),
                ),
                _LinkButton(text: "Politika e Privatësisë", onTap: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _LinkButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.primaryColor,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

class ReportContentDialog extends StatefulWidget {
  final Function(String reason) onReport;

  const ReportContentDialog({super.key, required this.onReport});

  @override
  State<ReportContentDialog> createState() => _ReportContentDialogState();
}

class _ReportContentDialogState extends State<ReportContentDialog> {
  String? _selectedReason;
  final List<String> _reasons = [
    'Gjuhë fyese',
    'Sjellje e papërshtatshme',
    'Spam',
    'Informacion i rremë',
    'Tjetër'
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text("Raporto Përmbajtjen", style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: _reasons.map((reason) => RadioListTile<String>(
          title: Text(reason, style: const TextStyle(fontSize: 14)),
          value: reason,
          groupValue: _selectedReason,
          activeColor: AppTheme.primaryColor,
          onChanged: (val) => setState(() => _selectedReason = val),
          contentPadding: EdgeInsets.zero,
        )).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Anulo", style: TextStyle(color: AppTheme.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _selectedReason == null ? null : () => widget.onReport(_selectedReason!),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("Dërgo", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
