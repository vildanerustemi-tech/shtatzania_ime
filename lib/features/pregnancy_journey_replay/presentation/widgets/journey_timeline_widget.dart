import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/pregnancy_memory.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class JourneyTimelineWidget extends StatelessWidget {
  final List<PregnancyMemory> memories;

  const JourneyTimelineWidget({super.key, required this.memories});

  @override
  Widget build(BuildContext context) {
    // Sort memories by week
    final sortedMemories = List<PregnancyMemory>.from(memories)
      ..sort((a, b) => a.pregnancyWeek.compareTo(b.pregnancyWeek));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: sortedMemories.length,
      itemBuilder: (context, index) {
        final memory = sortedMemories[index];
        final bool isLast = index == sortedMemories.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTimelineIndicator(memory, isLast),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: _buildMemoryCard(context, memory),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineIndicator(PregnancyMemory memory, bool isLast) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: BabyTheme.primary.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: BabyTheme.primary.withOpacity(0.3), width: 2),
          ),
          child: Center(
            child: Text(
              '${memory.pregnancyWeek}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: BabyTheme.primary,
                fontSize: 16,
              ),
            ),
          ),
        ),
        if (!isLast)
          Expanded(
            child: Container(
              width: 2,
              color: BabyTheme.primary.withOpacity(0.2),
            ),
          ),
      ],
    );
  }

  Widget _buildMemoryCard(BuildContext context, PregnancyMemory memory) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (memory.mediaUrl != null && memory.mediaUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Image.network(
                memory.mediaUrl!,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 180,
                  color: Colors.grey.shade100,
                  child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 180,
                    color: Colors.grey.shade100,
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: _buildTypeBadge(context, memory.type)),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('dd MMM yyyy', locale).format(memory.createdAt),
                      style: const TextStyle(fontSize: 11, color: BabyTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  memory.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(BuildContext context, MemoryType type) {
    final l10n = AppLocalizations.of(context)!;
    IconData icon;
    Color color;
    String label;

    switch (type) {
      case MemoryType.photo:
        icon = Icons.camera_alt_rounded;
        color = Colors.blue;
        label = l10n.camera;
        break;
      case MemoryType.note:
        icon = Icons.edit_note_rounded;
        color = Colors.orange;
        label = l10n.diary;
        break;
      case MemoryType.moment:
        icon = Icons.favorite_rounded;
        color = Colors.pink;
        label = l10n.memorySubTitle; // Fallback or specific key
        break;
      default:
        icon = Icons.star_rounded;
        color = Colors.purple;
        label = l10n.memoryBookTitle;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
