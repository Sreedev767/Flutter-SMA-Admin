import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class AvatarWidget extends StatelessWidget {
  final String initials;
  final String? imageUrl;
  final double radius;
  final VoidCallback? onTap;

  const AvatarWidget({
    super.key,
    required this.initials,
    this.imageUrl,
    this.radius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget circleContent = CircleAvatar(
      radius: radius,
      backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
      backgroundImage: hasImage ? NetworkImage(imageUrl!) : null,
      child: !hasImage
          ? Text(
              initials.isNotEmpty ? initials : 'AD',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.7,
                color: isDark ? Colors.white : AppTheme.textPrimaryLight,
              ),
            )
          : null,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: circleContent,
      );
    }
    return circleContent;
  }
}
