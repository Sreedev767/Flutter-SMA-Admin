import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _wrap(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme(),
    darkTheme: AppTheme.darkTheme(),
    themeMode: mode,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: inner!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppButton — variants, sizes, >=48dp touch targets, loading & disabled', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'renders all 4 variants + compact pill with >=48dp touch target in ${mode.name} at 1.3x scale',
        (tester) async {
          var tapped = 0;
          await tester.pumpWidget(
            _wrap(
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      key: const Key('btn_primary'),
                      label: 'Primary CTA',
                      leadingIcon: CupertinoIcons.add,
                      expand: true,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_secondary'),
                      label: 'Secondary',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_destructive'),
                      label: 'Archive',
                      variant: AppButtonVariant.destructive,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_text'),
                      label: 'Cancel',
                      variant: AppButtonVariant.text,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_compact'),
                      label: 'Add',
                      size: AppButtonSize.compact,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_loading'),
                      label: 'Saving',
                      isLoading: true,
                      onPressed: () => tapped++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: const Key('btn_disabled'),
                      label: 'Disabled',
                      onPressed: null,
                    ),
                  ],
                ),
              ),
              mode: mode,
              textScale: 1.3,
            ),
          );
          await tester.pump();

          for (final key in [
            'btn_primary',
            'btn_secondary',
            'btn_destructive',
            'btn_text',
            'btn_compact',
          ]) {
            final size = tester.getSize(find.byKey(Key(key)));
            expect(
              size.height,
              greaterThanOrEqualTo(48.0),
              reason: '$key must have >= 48dp touch target',
            );
          }

          await tester.tap(find.byKey(const Key('btn_primary')));
          await tester.tap(find.byKey(const Key('btn_compact')));
          // Loading & disabled must NOT fire onPressed
          await tester.tap(find.byKey(const Key('btn_loading')));
          await tester.tap(find.byKey(const Key('btn_disabled')));
          await tester.pump();

          expect(tapped, 2);
          expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
        },
      );
    }
  });

  group('AppCard, StatusChip, AmountText & SectionHeader', () {
    testWidgets('StatusChip renders all 7 DormInStatus values with Indigo/Blue Occupied', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DormInStatus.values
                .map((s) => StatusChip(key: Key('chip_${s.name}'), status: s))
                .toList(),
          ),
          mode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();

      for (final status in DormInStatus.values) {
        expect(find.byKey(Key('chip_${status.name}')), findsOneWidget);
        expect(find.text(status.defaultLabel), findsOneWidget);
      }
    });

    testWidgets('AmountText formats Indian grouping with tabular figures, plus sign & suffix', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              AmountText(
                key: Key('amt_display'),
                amount: 124500,
                size: AmountTextSize.display,
                showPlusSign: true,
              ),
              AmountText(
                key: Key('amt_body'),
                amount: 8500.5,
                showDecimals: true,
                suffix: '/mo',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+₹1,24,500'), findsOneWidget);
      expect(find.text('₹8,500.50/mo'), findsOneWidget);

      final displayText = tester.widget<Text>(find.text('+₹1,24,500'));
      expect(
        displayText.style?.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    testWidgets('AppCard & SectionHeader trigger callbacks and handle 1.3x text scale cleanly', (tester) async {
      var cardTapped = false;
      var actionTapped = false;

      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SectionHeader(
                  title: 'Recent Rent Transactions',
                  subtitle: 'Verified immutable ledger entries',
                  actionLabel: 'View All',
                  onActionTap: () => actionTapped = true,
                ),
                const SizedBox(height: 12),
                AppCard(
                  onTap: () => cardTapped = true,
                  child: const Text('Room 101 · Bed A'),
                ),
              ],
            ),
          ),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('View All'));
      await tester.tap(find.text('Room 101 · Bed A'));
      await tester.pump();

      expect(actionTapped, isTrue);
      expect(cardTapped, isTrue);
    });
  });

  group('Shared States — EmptyState, ErrorState, OfflineState, PermissionDeniedState, SkeletonLoader', () {
    testWidgets('ErrorState invokes Retry callback; EmptyState & SkeletonLoader render cleanly in Dark & Reduced Motion', (tester) async {
      var retried = false;
      var emptyActed = false;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: ThemeMode.dark,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    EmptyState(
                      icon: CupertinoIcons.bed_double,
                      title: 'No Rooms',
                      message: 'Add your first room.',
                      actionLabel: 'Add Room',
                      onAction: () => emptyActed = true,
                    ),
                    const SizedBox(height: 12),
                    ErrorState(
                      message: 'Network timeout.',
                      onRetry: () => retried = true,
                    ),
                    const SizedBox(height: 12),
                    const OfflineState(),
                    const SizedBox(height: 12),
                    const PermissionDeniedState(),
                    const SizedBox(height: 12),
                    const SkeletonLoader.card(lines: 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Room'));
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      expect(emptyActed, isTrue);
      expect(retried, isTrue);
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Access Restricted'), findsOneWidget);
    });
  });

  group('AppTextField — BUG-33 reactive clear button, maxLength, inline validation & DS-01 Dark Mode', () {
    testWidgets('clear button stays hidden when empty, appears on input, and clears text cleanly', (tester) async {
      final formKey = GlobalKey<FormState>();
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);
      var clearedCount = 0;

      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: AppTextField(
                label: 'Resident Name',
                controller: ctrl,
                hintText: 'Search or type name',
                showClearButton: true,
                maxLength: 10,
                showCharacterCounter: true,
                onCleared: () => clearedCount++,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required field' : null,
              ),
            ),
          ),
          mode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();

      // Clear button hidden while empty
      expect(find.byKey(const Key('app_text_field_clear_btn')), findsNothing);
      expect(find.text('0/10'), findsOneWidget);

      // Trigger inline validation when empty
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Required field'), findsOneWidget);

      // Typing > 10 chars clamps to maxLength 10 AND reveals clear button (`BUG-33` fixed!)
      await tester.enterText(find.byType(TextFormField), '123456789012345');
      await tester.pumpAndSettle();

      expect(ctrl.text, '1234567890');
      expect(find.text('10/10'), findsOneWidget);
      expect(find.byKey(const Key('app_text_field_clear_btn')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('app_text_field_clear_btn'))).height,
        greaterThanOrEqualTo(48.0),
      );

      // Tap clear button -> clears text, hides button, invokes callback
      await tester.tap(find.byKey(const Key('app_text_field_clear_btn')));
      await tester.pumpAndSettle();

      expect(ctrl.text, isEmpty);
      expect(clearedCount, 1);
      expect(find.byKey(const Key('app_text_field_clear_btn')), findsNothing);
    });
  });

  group('ChipSelector, StepperField, DatePresetPicker & AmountQuickChips', () {
    testWidgets('StepperField clamps between min/max with >=48dp buttons at 1.3x text scale', (tester) async {
      var value = 1;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (_, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: StepperField(
                label: 'Number of Beds',
                subtitle: 'Between 1 and 3',
                value: value,
                min: 1,
                max: 3,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(const Key('stepper_increment_btn'))).height,
        greaterThanOrEqualTo(48.0),
      );

      // Decrement at min does nothing
      await tester.tap(find.byKey(const Key('stepper_decrement_btn')));
      await tester.pump();
      expect(value, 1);

      // Increment up to max (3), fourth tap stays clamped at 3
      await tester.tap(find.byKey(const Key('stepper_increment_btn')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stepper_increment_btn')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stepper_increment_btn')));
      await tester.pump();
      expect(value, 3);
    });

    testWidgets('DatePresetPicker switches Today / Tomorrow / +1 Month cleanly (incl. Jan 31 -> Feb 28)', (tester) async {
      // Pure unit check on month-end clamping
      expect(
        DatePresetPicker.addOneMonth(DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );

      final refToday = DateTime(2026, 6, 10);
      var selected = refToday;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (_, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: DatePresetPicker(
                label: 'Check-In Date',
                selectedDate: selected,
                referenceDate: refToday,
                onDateChanged: (d) => setState(() => selected = d),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('10 Jun 2026'), findsOneWidget);

      await tester.tap(find.text('Tomorrow'));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2026, 6, 11));
      expect(find.text('11 Jun 2026'), findsOneWidget);

      await tester.tap(find.text('+1 Month'));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2026, 7, 10));
      expect(find.text('10 Jul 2026'), findsOneWidget);
    });

    testWidgets('AmountQuickChips formats INR chips and triggers selection', (tester) async {
      double? picked;
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: AmountQuickChips(
              label: 'Quick Amounts',
              amounts: const [5000, 8500, 12000],
              selectedAmount: 8500,
              onSelected: (v) => picked = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹5,000'), findsOneWidget);
      expect(find.text('₹8,500'), findsOneWidget);
      expect(find.text('₹12,000'), findsOneWidget);

      await tester.tap(find.text('₹12,000'));
      await tester.pump();
      expect(picked, 12000);
    });
  });

  group('BottomSheetScaffold & SearchableSelectorSheet', () {
    testWidgets('showDesignBottomSheet renders drag handle, title, body, and sticky footer', (tester) async {
      var confirmed = false;

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => Center(
              child: AppButton(
                label: 'Open Sheet',
                onPressed: () => showDesignBottomSheet<void>(
                  context: ctx,
                  title: 'Collect Rent',
                  subtitle: 'Room 101 · Bed A',
                  bodyBuilder: (_) => const Text('Sheet Body Content'),
                  footerBuilder: (sheetCtx) => AppButton(
                    label: 'Confirm Payment',
                    expand: true,
                    onPressed: () {
                      confirmed = true;
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
          mode: ThemeMode.dark,
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bottom_sheet_drag_handle')), findsOneWidget);
      expect(find.byKey(const Key('bottom_sheet_sticky_footer')), findsOneWidget);
      expect(find.text('Collect Rent'), findsOneWidget);
      expect(find.text('Sheet Body Content'), findsOneWidget);

      await tester.tap(find.text('Confirm Payment'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    });

    testWidgets('showSearchableSelectorSheet filters rooms/beds live, shows EmptyState on miss, and returns selection', (tester) async {
      String? chosen;

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => Center(
              child: AppButton(
                label: 'Pick Room',
                onPressed: () async {
                  chosen = await showSearchableSelectorSheet<String>(
                    context: ctx,
                    title: 'Select Bed',
                    searchHint: 'Search bed...',
                    items: const ['101-A', '101-B', '201-A'],
                    selectedItem: '101-A',
                    labelBuilder: (s) => 'Bed $s',
                    statusBuilder: (s) => s == '101-B'
                        ? DormInStatus.occupied
                        : DormInStatus.vacant,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick Room'));
      await tester.pumpAndSettle();

      expect(find.text('Bed 101-A'), findsOneWidget);
      expect(find.text('Bed 201-A'), findsOneWidget);

      // Filter to non-existent item -> EmptyState
      await tester.enterText(find.byKey(const Key('selector_search_field')), '999');
      await tester.pumpAndSettle();
      expect(find.text('No Matches Found'), findsOneWidget);

      // Clear search -> full list returns, select Bed 201-A
      await tester.tap(find.byKey(const Key('app_text_field_clear_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bed 201-A'));
      await tester.pumpAndSettle();

      expect(chosen, '201-A');
    });
  });

  group('TopLevelHeader, DrillDownHeader (safe back) & MaxWidthContainer', () {
    testWidgets('DrillDownHeader falls back cleanly to fallbackRoute when GoRouter cannot pop (BUG-16)', (tester) async {
      final router = GoRouter(
        initialLocation: '/rooms/101',
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, _) => const Scaffold(
              body: Column(
                children: [
                  TopLevelHeader(
                    title: 'Dashboard',
                    subtitle: 'DormIn Koramangala',
                  ),
                  Text('Dashboard Landing'),
                ],
              ),
            ),
          ),
          GoRoute(
            path: '/rooms/101',
            builder: (_, _) => const Scaffold(
              appBar: DrillDownHeader(
                title: 'Room 101',
                fallbackRoute: '/dashboard',
              ),
              body: Text('Room Details Body'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.lightTheme(),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room 101'), findsOneWidget);
      await tester.tap(find.byKey(const Key('drill_down_back_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Landing'), findsOneWidget);
    });

    testWidgets('MaxWidthContainer.form caps at 640px and MaxWidthContainer.data caps at 1040px on 1440px desktop', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              MaxWidthContainer.form(
                applyHorizontalGutter: false,
                child: SizedBox(
                  key: Key('form_box'),
                  width: double.infinity,
                  height: 40,
                ),
              ),
              MaxWidthContainer.data(
                applyHorizontalGutter: false,
                child: SizedBox(
                  key: Key('data_box'),
                  width: double.infinity,
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byKey(const Key('form_box'))).width, 640.0);
      expect(tester.getSize(find.byKey(const Key('data_box'))).width, 1040.0);
    });
  });
}
