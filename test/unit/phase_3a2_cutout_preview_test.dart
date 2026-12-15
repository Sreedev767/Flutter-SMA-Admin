import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_app/core/design/gallery/design_gallery_page.dart';
import 'package:admin_app/core/design/gallery/isometric_cutout_preview_page.dart';
import 'package:admin_app/core/theme/app_theme.dart';

void main() {
  group('Phase 3 Step 3a-2 Sub-step 1 — Transparent Isometric PNG Cut-Outs', () {
    const assetPaths = <String, String>{
      'hostel': 'assets/images/property/hostel_3d.png',
      'pg': 'assets/images/property/pg_3d.png',
      'hotel': 'assets/images/property/hotel_3d.png',
      'stay': 'assets/images/property/stay_3d.png',
    };

    testWidgets(
      'all 4 archetype PNG cutouts decode cleanly in Flutter as RGBA with transparent corners and opaque interior',
      (tester) async {
        await tester.runAsync(() async {
          for (final entry in assetPaths.entries) {
            final file = File(entry.value);
            expect(
              file.existsSync(),
              isTrue,
              reason: '${entry.key} PNG missing',
            );

            final bytes = file.readAsBytesSync();
            final codec = await ui.instantiateImageCodec(bytes);
            final frame = await codec.getNextFrame();
            final image = frame.image;
            final rgba = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            expect(rgba, isNotNull, reason: '${entry.key} RGBA decode failed');

            final w = image.width;
            final h = image.height;
            int alphaAt(int x, int y) => rgba!.getUint8((y * w + x) * 4 + 3);

            // All 4 outer corners must be fully transparent (alpha == 0)
            expect(alphaAt(0, 0), 0, reason: '${entry.key} top-left corner');
            expect(
              alphaAt(w - 1, 0),
              0,
              reason: '${entry.key} top-right corner',
            );
            expect(
              alphaAt(0, h - 1),
              0,
              reason: '${entry.key} bottom-left corner',
            );
            expect(
              alphaAt(w - 1, h - 1),
              0,
              reason: '${entry.key} bottom-right corner',
            );

            // Center interior pixel must be fully opaque (alpha == 255)
            expect(
              alphaAt(w ~/ 2, h ~/ 2),
              255,
              reason: '${entry.key} center interior must be opaque',
            );

            image.dispose();
            codec.dispose();
          }
        });
      },
    );

    testWidgets(
      'IsometricCutoutPreviewPage renders all 4 archetypes on #FFFFFF and #1C1C1E at 1x and 3x without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            home: const IsometricCutoutPreviewPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('isometric_cutout_preview_page')),
          findsOneWidget,
        );
        for (final key in assetPaths.keys) {
          expect(find.byKey(Key('cutout_card_$key')), findsOneWidget);
          expect(find.byKey(Key('cutout_${key}_light_1x')), findsOneWidget);
          expect(find.byKey(Key('cutout_${key}_dark_1x')), findsOneWidget);
          expect(find.byKey(Key('cutout_${key}_light_3x')), findsOneWidget);
          expect(find.byKey(Key('cutout_${key}_dark_3x')), findsOneWidget);
        }

        // Switching 3x zoom edge focus updates badges cleanly
        await tester.tap(find.byKey(const Key('cutout_focus_top')));
        await tester.pumpAndSettle();
        expect(find.textContaining('3x (Top)'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'DesignGalleryPage opens IsometricCutoutPreviewPage from its debug toolbar',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            home: const DesignGalleryPage(),
          ),
        );
        // DesignGalleryPage mounts SkeletonLoader + loading AppButton (infinite
        // animations), so pump a fixed frame duration instead of pumpAndSettle.
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.byKey(const Key('gallery_open_cutouts_preview')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(const Key('isometric_cutout_preview_page')),
          findsOneWidget,
        );
      },
    );
  });
}
