import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/design/gallery/design_gallery_page.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });
  group('Phase 3 Step 1 — Semantic Colors & WCAG 2.1 AA Contrast Proof', () {
    for (final entry in <(String, DesignColorTokens)>[
      ('Light', DesignColorTokens.light()),
      ('Dark', DesignColorTokens.dark()),
    ]) {
      final modeName = entry.$1;
      final tokens = entry.$2;

      test('$modeName text inks meet WCAG AA (>= 4.5:1) on surface & background', () {
        for (final surfacePair in <(String, Color)>[
          ('surface', tokens.surface),
          ('background', tokens.background),
        ]) {
          expect(
            DesignColorTokens.contrastRatio(tokens.textPrimary, surfacePair.$2),
            greaterThanOrEqualTo(4.5),
            reason: '$modeName textPrimary on ${surfacePair.$1}',
          );
          expect(
            DesignColorTokens.contrastRatio(
              tokens.textSecondary,
              surfacePair.$2,
            ),
            greaterThanOrEqualTo(4.5),
            reason: '$modeName textSecondary on ${surfacePair.$1}',
          );
          expect(
            DesignColorTokens.contrastRatio(
              tokens.textTertiary,
              surfacePair.$2,
            ),
            greaterThanOrEqualTo(4.5),
            reason: '$modeName textTertiary on ${surfacePair.$1}',
          );
          expect(
            DesignColorTokens.contrastRatio(tokens.brandText, surfacePair.$2),
            greaterThanOrEqualTo(4.5),
            reason: '$modeName brandText on ${surfacePair.$1}',
          );
        }

        // White text on solid DormIn Crimson primary button
        expect(
          DesignColorTokens.contrastRatio(tokens.onBrand, tokens.brandPrimary),
          greaterThanOrEqualTo(4.5),
          reason: '$modeName onBrand on brandPrimary',
        );
      });

      test('$modeName all 7 canonical statuses + info meet WCAG AA (>= 4.5:1)', () {
        for (final status in DormInStatus.values) {
          final st = tokens.status(status);
          final cr = DesignColorTokens.contrastRatio(
            st.foreground,
            st.background,
          );
          expect(
            cr,
            greaterThanOrEqualTo(4.5),
            reason:
                '$modeName status.${status.name} fg/bg contrast ${cr.toStringAsFixed(2)} < 4.5',
          );
        }

        expect(
          DesignColorTokens.contrastRatio(
            tokens.info.foreground,
            tokens.info.background,
          ),
          greaterThanOrEqualTo(4.5),
          reason: '$modeName info fg/bg contrast < 4.5',
        );
      });
    }

    test('preserves DormIn Crimson brand accent (#E11D48), OLED dark canvas (#000000), and distinct Indigo/Blue Occupied status', () {
      final light = DesignColorTokens.light();
      final dark = DesignColorTokens.dark();

      expect(light.brandPrimary, const Color(0xFFE11D48));
      expect(dark.brandPrimary, const Color(0xFFE11D48));
      expect(light.background, const Color(0xFFF2F2F7));
      expect(dark.background, const Color(0xFF000000));
      expect(dark.surface, const Color(0xFF1C1C1E));

      // Tweak #1: Occupied is distinct Blue/Indigo (never Crimson or Overdue Red)
      expect(light.statusOccupied.accent, isNot(light.brandPrimary));
      expect(light.statusOccupied.accent, isNot(light.statusOverdue.accent));
      expect(light.statusOccupied.foreground.b, greaterThan(light.statusOccupied.foreground.r));
      expect(dark.statusOccupied.accent, isNot(dark.brandPrimary));
      expect(dark.statusOccupied.accent, isNot(dark.statusOverdue.accent));
      expect(dark.statusOccupied.foreground.b, greaterThan(dark.statusOccupied.foreground.r));
    });
  });

  group('Phase 3 Step 1 — Typography, Spacing, Radii & Theme Integration', () {
    test('typography enforces >= 14sp body floor, bundled local Malayalam fallback, w700 titleLarge, w800 display-only, and tabular money figures', () {
      final typo = DesignTypography.standard();

      expect(typo.body.fontSize, greaterThanOrEqualTo(14.0));
      expect(typo.bodyStrong.fontSize, greaterThanOrEqualTo(14.0));
      expect(typo.bodyLarge.fontSize, greaterThanOrEqualTo(14.0));

      // Tweak #3: titleLarge is w700; display & moneyDisplay are the only w800 tokens
      expect(typo.display.fontWeight, FontWeight.w800);
      expect(typo.moneyDisplay.fontWeight, FontWeight.w800);
      expect(typo.titleLarge.fontWeight, FontWeight.w700);
      expect(typo.title.fontWeight, FontWeight.w700);
      expect(typo.moneyTitle.fontWeight, FontWeight.w700);

      for (final style in [
        typo.display,
        typo.titleLarge,
        typo.title,
        typo.titleSmall,
        typo.bodyLarge,
        typo.body,
        typo.bodyStrong,
        typo.label,
        typo.labelCompact,
        typo.caption,
        typo.moneyDisplay,
        typo.moneyTitle,
        typo.moneyBody,
        typo.moneyCaption,
      ]) {
        expect(style.fontFamily, 'Plus Jakarta Sans');
        expect(
          style.fontFamilyFallback,
          contains('Noto Sans Malayalam'),
          reason: 'Every style must include bundled Noto Sans Malayalam fallback',
        );
      }

      for (final moneyStyle in [
        typo.moneyDisplay,
        typo.moneyTitle,
        typo.moneyBody,
        typo.moneyCaption,
        typo.body.tabular,
      ]) {
        expect(
          moneyStyle.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
      }
    });

    test('formatInr applies Indian digit grouping cleanly', () {
      expect(DesignTypography.formatInr(0), '₹0');
      expect(DesignTypography.formatInr(850), '₹850');
      expect(DesignTypography.formatInr(8500), '₹8,500');
      expect(DesignTypography.formatInr(124500), '₹1,24,500');
      expect(DesignTypography.formatInr(1234567), '₹12,34,567');
      expect(
        DesignTypography.formatInr(-2250.5, showDecimals: true),
        '-₹2,250.50',
      );
    });

    test('spacing adheres to strict 4pt grid and canonical radii/max-widths', () {
      const steps = [
        DesignSpacing.s0,
        DesignSpacing.s4,
        DesignSpacing.s8,
        DesignSpacing.s12,
        DesignSpacing.s16,
        DesignSpacing.s20,
        DesignSpacing.s24,
        DesignSpacing.s32,
        DesignSpacing.s40,
        DesignSpacing.s48,
        DesignSpacing.s56,
        DesignSpacing.s64,
      ];
      for (final step in steps) {
        expect(step % 4.0, 0.0, reason: '$step is not on the 4pt grid');
      }

      expect(DesignSpacing.minTouchTarget, greaterThanOrEqualTo(48.0));
      expect(DesignSpacing.maxFormWidth, 640.0);
      expect(DesignSpacing.maxDataWidth, 1040.0);

      expect(DesignRadii.card, 20.0);
      expect(DesignRadii.tile, 14.0);
      expect(DesignRadii.chip, 12.0);
      expect(DesignRadii.cornerSmoothing, 0.7);
    });

    test('DS-01: AppTheme registers DesignTokensExtension and brightness-matched cupertinoOverrideTheme', () {
      final light = AppTheme.lightTheme();
      final dark = AppTheme.darkTheme();

      final lightExt = light.extension<DesignTokensExtension>();
      final darkExt = dark.extension<DesignTokensExtension>();

      expect(lightExt, isNotNull);
      expect(darkExt, isNotNull);
      expect(light.cupertinoOverrideTheme?.brightness, Brightness.light);
      expect(dark.cupertinoOverrideTheme?.brightness, Brightness.dark);
      expect(
        dark.cupertinoOverrideTheme?.primaryColor,
        const Color(0xFFE11D48),
      );

      // Verify smooth ThemeExtension lerp
      final mid = lightExt!.lerp(darkExt, 0.5);
      expect(mid.colors.brandPrimary, const Color(0xFFE11D48));
    });

    testWidgets(
      'DS-01: MaterialApp with AppTheme.darkTheme() propagates Brightness.dark into CupertinoTextField even on a light OS',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: ThemeMode.dark,
            home: const Scaffold(
              body: Center(
                child: CupertinoTextField(key: Key('ds01_dark_cup_field')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final ctx = tester.element(find.byKey(const Key('ds01_dark_cup_field')));
        expect(CupertinoTheme.of(ctx).brightness, Brightness.dark);
      },
    );
  });

  group('Phase 3 Step 1 — Debug Component Gallery (Light, Dark & Text Scale)', () {
    testWidgets(
      'renders all 7 statuses, Malayalam fallback, tabular INR, and switches Light -> Dark with dark CupertinoTheme (DS-01)',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            home: const DesignGalleryPage(
              initialMode: DesignGalleryThemeMode.light,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byKey(const Key('design_gallery_page')), findsOneWidget);
        expect(find.byKey(const Key('gallery_canvas_light')), findsOneWidget);
        expect(find.text('LIGHT · APPLE HIG'), findsOneWidget);

        // Verify all 7 canonical statuses render
        for (final status in DormInStatus.values) {
          expect(
            find.textContaining(status.defaultLabel),
            findsWidgets,
            reason: 'Missing status ${status.defaultLabel}',
          );
        }

        // Verify Malayalam fallback sample & tabular Indian Rupee formatting
        expect(find.textContaining('ഡോർമിൻ ഹോസ്റ്റൽ'), findsOneWidget);
        expect(find.text('₹1,24,500'), findsOneWidget);

        // Switch to Dark mode
        await tester.tap(find.text('Dark'));
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byKey(const Key('gallery_canvas_dark')), findsOneWidget);
        expect(find.text('DARK · PURE OLED'), findsOneWidget);

        // Verify DS-01: CupertinoTheme inside dark canvas resolves Brightness.dark
        final cupCtx = tester.element(
          find.byKey(const Key('gallery_cupertino_field')),
        );
        expect(CupertinoTheme.of(cupCtx).brightness, Brightness.dark);

        // Toggle 1.3x text scale accessibility preview -> zero overflow
        await tester.tap(find.byKey(const Key('gallery_text_scale_toggle')));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Scale 1.3x'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Side-by-Side Light + Pure OLED Dark preview cleanly on Desktop Web width',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            home: const DesignGalleryPage(
              initialMode: DesignGalleryThemeMode.sideBySide,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byKey(const Key('gallery_canvas_light')), findsOneWidget);
        expect(find.byKey(const Key('gallery_canvas_dark')), findsOneWidget);
        expect(find.text('LIGHT · APPLE HIG'), findsOneWidget);
        expect(find.text('DARK · PURE OLED'), findsOneWidget);
      },
    );
  });
}
