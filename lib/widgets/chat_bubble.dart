import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class ChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;

  const ChatBubble({super.key, required this.text, required this.isMe});

  // Premium Wellbeing Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kTextDark = Color(0xFF2D3142);
  static const kWhite = Colors.white;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: 8,
          bottom: 8,
          left: isMe ? 60 : 20,
          right: isMe ? 20 : 60,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isMe ? kPrimary : kWhite,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: Radius.circular(isMe ? 24 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 24),
          ),
          boxShadow: [
            BoxShadow(
              color: isMe
                  ? kPrimary.withOpacity(0.15)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
          border: isMe ? null : Border.all(color: Colors.black.withOpacity(0.03), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 12),
                  const SizedBox(width: 6),
                  Text(
                    l10n.aiLabel,
                    style: TextStyle(
                      color: kPrimary.withOpacity(0.8),
                      fontWeight: FontWeight.w900,
                      fontSize: 9,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              text,
              style: TextStyle(
                color: isMe ? kWhite : kTextDark,
                fontSize: 15,
                fontWeight: isMe ? FontWeight.w600 : FontWeight.w500,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
