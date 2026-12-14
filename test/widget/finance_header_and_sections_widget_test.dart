import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/report/domain/filters/report_filter.dart';
import 'package:admin_app/features/report/presentation/finance_dashboard/widgets/finance_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapWithTheme(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('FinanceHeader Interaction Tests', () {
    testWidgets('renders Filter and Recent Transactions icons, removes Refresh button', (tester) async {
      bool recentTapped = false;
      DateTime? confirmedFrom;
      DateTime? confirmedTo;
      DateRangePreset? confirmedPreset;

      await tester.pumpWidget(
        _wrapWithTheme(
          FinanceHeader(
            propertyName: 'Grand Palms',
            filter: const ReportFilter(),
            onDateRangeChanged: (from, to, preset) {
              confirmedFrom = from;
              confirmedTo = to;
              confirmedPreset = preset;
            },
            onRecentTransactions: () => recentTapped = true,
          ),
        ),
      );

      // Verify Header Titles & Subtitles
      expect(find.text('Finance'), findsOneWidget);
      expect(find.text('Grand Palms'), findsOneWidget);

      // Refresh button must NOT exist in the header
      expect(find.byIcon(Icons.refresh_rounded), findsNothing);

      // Filter and Recent Transactions buttons must be PRESENT at top-right
      expect(find.byKey(const Key('finance_filter_button')), findsOneWidget);
      expect(find.byKey(const Key('finance_recent_transactions_button')), findsOneWidget);
      expect(find.byIcon(Icons.filter_list_rounded), findsOneWidget);
      expect(find.byIcon(Icons.history_rounded), findsOneWidget);

      // Tap Recent Transactions icon and verify callback
      await tester.tap(find.byKey(const Key('finance_recent_transactions_button')));
      await tester.pump();
      expect(recentTapped, isTrue);

      // Tap Filter icon and verify DateRangePickerBottomSheet opens
      await tester.tap(find.byKey(const Key('finance_filter_button')));
      await tester.pumpAndSettle();

      // Date range bottom sheet options appear
      expect(find.text('Current month'), findsOneWidget);
      expect(find.text('Last 3 months'), findsOneWidget);
      expect(find.text('Last financial year'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);

      // Select 'Last 3 months' preset and confirm
      await tester.tap(find.text('Last 3 months'));
      await tester.pump();

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      // Verify selected range was applied and synchronized
      expect(confirmedPreset, DateRangePreset.last3Months);
      expect(confirmedFrom, isNotNull);
      expect(confirmedTo, isNotNull);
    });

    testWidgets('redundant date pill is removed from header', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          FinanceHeader(
            propertyName: 'Grand Palms',
            filter: const ReportFilter(preset: DateRangePreset.lastFinancialYear),
            onDateRangeChanged: (from, to, preset) {},
            onRecentTransactions: () {},
          ),
        ),
      );

      // Header does NOT render the date range pill
      expect(find.byKey(const Key('finance_date_range_pill')), findsNothing);
      expect(find.text('Last Financial Year'), findsNothing);
    });
  });
}
