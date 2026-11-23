import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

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

  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: kBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: kPrimary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_rounded, size: 54, color: kPrimary),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.forumConsentTitle,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: kTextDark,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.forumConsentText,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: kTextGrey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Checkbox
            InkWell(
              onTap: () => setState(() => _isAccepted = !_isAccepted),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isAccepted ? kPrimary : Colors.black.withOpacity(0.05),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _isAccepted ? kPrimary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _isAccepted ? kPrimary : kTextGrey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: _isAccepted
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.forumConsentAgree,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kTextDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Buttons
            ElevatedButton(
              onPressed: _isAccepted ? widget.onAccept : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 64),
                backgroundColor: kPrimary,
                disabledBackgroundColor: kPrimary.withOpacity(0.3),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              child: Text(l10n.startNow.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: widget.onDecline,
              child: Text(l10n.forumNotNow, style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700)),
            ),
          ],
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
  static const kPrimary = Color(0xFFFF5F9E);
  static const kTextDark = Color(0xFF2D3142);

  List<String> _getReasons(AppLocalizations l10n) => [
    l10n.forumReportReasonOffensive,
    l10n.forumReportReasonInappropriate,
    l10n.forumReportReasonSpam,
    l10n.forumReportReasonFalseInfo,
    l10n.forumReportReasonOther
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reasons = _getReasons(l10n);

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      title: Text(l10n.forumReport, style: const TextStyle(fontWeight: FontWeight.w900, color: kTextDark)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: reasons.map((reason) => RadioListTile<String>(
          title: Text(reason, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kTextDark)),
          value: reason,
          groupValue: _selectedReason,
          activeColor: kPrimary,
          onChanged: (val) => setState(() => _selectedReason = val),
          contentPadding: EdgeInsets.zero,
        )).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.anulo, style: const TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          onPressed: _selectedReason == null ? null : () => widget.onReport(_selectedReason!),
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(l10n.sendBtn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
