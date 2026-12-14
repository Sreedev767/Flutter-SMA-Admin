import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'design_gallery_page.dart';

/// Standalone debug-only launcher for inspecting the DormIn `/core/design`
/// token & component gallery without modifying production routes or signing in:
///
/// ```
/// flutter run -t lib/core/design/gallery/design_gallery_main.dart -d chrome
/// ```
void main() {
  assert(
    kDebugMode,
    'design_gallery_main.dart is strictly debug-only and must not ship.',
  );
  runApp(
    MaterialApp(
      title: 'DormIn Design System Gallery (Debug)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      home: const DesignGalleryPage(
        initialMode: DesignGalleryThemeMode.sideBySide,
      ),
    ),
  );
}
