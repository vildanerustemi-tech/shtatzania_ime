import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class CountdownCard extends StatelessWidget {
  final DateTime dueDate;

  const CountdownCard({super.key, required this.dueDate});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final daysLeft = due.difference(today).inDays;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildInfoItem(
            context,
            '📅 Data e lindjes',
            DateFormat('d MMMM yyyy', 'sq').format(dueDate),
            crossAxisAlignment: CrossAxisAlignment.start,
          ),
          const Spacer(),
          Container(
            height: 40,
            width: 1,
            color: AppTheme.primaryColor.withOpacity(0.1),
          ),
          const Spacer(),
          _buildInfoItem(
            context,
            '⏳ Ditë të mbetura',
            daysLeft > 0 ? '$daysLeft ditë' : 'Bebi mund të vijë çdo moment 💖',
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
    String value, {
    required CrossAxisAlignment crossAxisAlignment,
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: FontWeight.w800,
            color: isHighlight ? AppTheme.primaryColor : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
