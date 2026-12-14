import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../foundation/colors/app_colors.dart';

/// Minimal Apple HIG AppBar with strictly `CupertinoIcons.chevron_back` back button
/// and crisp hairline separator. Zero glass blur or heavy Material chrome.
class IosMinimalAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool centerTitle;
  final bool showBottomBorder;
  final Color? backgroundColor;

  const IosMinimalAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBack,
    this.actions,
    this.centerTitle = true,
    this.showBottomBorder = true,
    this.backgroundColor,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg =
        backgroundColor ??
        (isDark ? AppColors.darkBackground : AppColors.lightBackground);
    final fg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final divider = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final canPop = Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: showBackButton && (onBack != null || canPop)
          ? IconButton(
              icon: Icon(CupertinoIcons.chevron_back, size: 22, color: fg),
              tooltip: 'Back',
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: subtitle == null
          ? Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.35,
                color: fg,
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: centerTitle
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: fg,
                  ),
                ),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: subColor,
                  ),
                ),
              ],
            ),
      actions: actions,
      bottom: showBottomBorder
          ? PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(height: 0.5, color: divider),
            )
          : null,
    );
  }
}
