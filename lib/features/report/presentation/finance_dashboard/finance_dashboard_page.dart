import 'package:flutter/widgets.dart';

import '../../../finance/presentation/pages/unified_finance_hub_page.dart';

/// Canonical `/finance` screen delegating directly to the Sprint 2E
/// [UnifiedFinanceHubPage] (Overview P&L, Rent & Dues, Expenses, and all 8
/// embedded Reports).
class FinanceDashboardPage extends StatelessWidget {
  final String? initialTab;

  const FinanceDashboardPage({super.key, this.initialTab});

  @override
  Widget build(BuildContext context) {
    return UnifiedFinanceHubPage(initialTab: initialTab);
  }
}
