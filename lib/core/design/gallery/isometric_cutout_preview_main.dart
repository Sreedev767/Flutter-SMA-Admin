import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'isometric_cutout_preview_page.dart';

/// Standalone debug-only launcher for inspecting the 4 transparent isometric
/// PNG cut-outs on Light (`#FFFFFF`) and OLED Dark (`#1C1C1E`) at 1x & 3x zoom:
///
/// ```
/// flutter run -t lib/core/design/gallery/isometric_cutout_preview_main.dart -d chrome
/// ```
void main() {
  assert(
    kDebugMode,
    'isometric_cutout_preview_main.dart is strictly debug-only and must not ship.',
  );
  runApp(
    MaterialApp(
      title: 'DormIn Isometric Cut-Outs Preview (Debug)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      home: const IsometricCutoutPreviewPage(),
    ),
  );
}
