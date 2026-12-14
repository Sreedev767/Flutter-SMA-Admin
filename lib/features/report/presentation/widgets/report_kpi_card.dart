import 'package:flutter/material.dart';
import '../../../../core/design_system/components/cards/app_kpi_card.dart';

/// Legacy ReportKpiCard adapter delegating styling to AppKpiCard design system component.
class ReportKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;

  const ReportKpiCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.accentColor = const Color(0xFF14B8A6),
  });

  @override
  Widget build(BuildContext context) {
    return AppKpiCard(
      title: title,
      value: value,
      subtitle: subtitle,
      icon: icon,
      accentColor: accentColor,
    );
  }
}
