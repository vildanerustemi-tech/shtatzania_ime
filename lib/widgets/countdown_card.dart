import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class CountdownCard extends StatelessWidget {
  final DateTime dueDate;

  const CountdownCard({super.key, required this.dueDate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final daysLeft = due.difference(today).inDays;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: AppTheme.softCardDecoration,
      child: Row(
        children: [
          _buildInfoItem(
            context,
            l10n.birthDate,
            DateFormat.yMMMMd(localeCode).format(dueDate),
            Icons.calendar_today_rounded,
            crossAxisAlignment: CrossAxisAlignment.start,
          ),
          const Spacer(),
          Container(
            height: 30,
            width: 1.5,
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const Spacer(),
          _buildInfoItem(
            context,
            l10n.remainingDays,
            daysLeft > 0 ? l10n.daysRemaining(daysLeft) : l10n.babyWelcome,
            Icons.timer_outlined,
            crossAxisAlignment: CrossAxisAlignment.end,
            isHighlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    required CrossAxisAlignment crossAxisAlignment,
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (crossAxisAlignment == CrossAxisAlignment.start) ...[
              Icon(icon, size: 12, color: AppTheme.textSecondary.withOpacity(0.5)),
              const SizedBox(width: 6),
            ],
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary.withOpacity(0.7),
                letterSpacing: 0.5,
              ),
            ),
            if (crossAxisAlignment == CrossAxisAlignment.end) ...[
              const SizedBox(width: 6),
              Icon(icon, size: 12, color: AppTheme.textSecondary.withOpacity(0.5)),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 15,
            fontWeight: FontWeight.w800,
            color: isHighlight ? AppTheme.primaryColor : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
