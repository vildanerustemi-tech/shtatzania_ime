import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? displayName;
  final double radius;
  final double? fontSize;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.displayName,
    this.radius = 20,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      backgroundImage: (photoUrl != null && photoUrl!.isNotEmpty)
          ? NetworkImage(photoUrl!)
          : null,
      onBackgroundImageError: (photoUrl != null && photoUrl!.isNotEmpty)
          ? (exception, stackTrace) {
              // Handle error silently, the child will be shown instead
            }
          : null,
      child: (photoUrl == null || photoUrl!.isEmpty)
          ? _buildPlaceholder(context)
          : null,
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    String initials = '?';
    if (displayName != null && displayName!.trim().isNotEmpty) {
      initials = displayName!.trim()[0].toUpperCase();
    }

    return Text(
      initials,
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontSize: fontSize ?? (radius * 0.8),
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
