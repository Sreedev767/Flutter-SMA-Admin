import 'package:flutter/material.dart';
import '../components/buttons/app_button.dart';
import '../components/cards/app_card.dart';
import '../components/feedback/app_badge.dart';
import '../components/inputs/app_search_bar.dart';
import '../components/inputs/app_text_field.dart';
import '../components/tables/app_data_table.dart';
import '../foundation/brand/brand_config.dart';
import '../foundation/brand/brand_registry.dart';
import '../foundation/spacing/spacing_tokens.dart';
import '../layouts/page_header.dart';
import '../layouts/page_scaffold.dart';
import '../theme/app_theme_extension.dart';

/// Design System Interactive Visual Showcase 3.0.
class DesignSystemShowcasePage extends StatefulWidget {
  const DesignSystemShowcasePage({super.key});

  @override
  State<DesignSystemShowcasePage> createState() => _DesignSystemShowcasePageState();
}

class _DesignSystemShowcasePageState extends State<DesignSystemShowcasePage> {
  BrandConfig _activeBrand = BrandRegistry.dorminBrand;

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return PageScaffold(
      header: PageHeader(
        title: 'Design System Showcase 3.0',
        subtitle: 'Multi-Brand Engine, Adaptive Data Tables & Enterprise Token Gallery',
        onBackTap: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Multi-Brand Engine Switcher
            Text('Multi-Brand Engine', style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: BrandRegistry.allBrands.map((b) {
                final isSelected = b.id == _activeBrand.id;
                return ChoiceChip(
                  label: Text(b.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _activeBrand = b);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 2. Color Palette Tokens
            Text('Semantic Color Tokens', style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildColorSwatch('Brand Primary', _activeBrand.primaryColor),
                _buildColorSwatch('Brand Secondary', _activeBrand.secondaryColor),
                _buildColorSwatch('Background', colors.background),
                _buildColorSwatch('Surface', colors.surface),
                _buildColorSwatch('Container', colors.surfaceContainer),
                _buildColorSwatch('Success', colors.success),
                _buildColorSwatch('Warning', colors.warning),
                _buildColorSwatch('Danger', colors.danger),
                _buildColorSwatch('Info', colors.info),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Buttons & Badges
            Text('Buttons & Status Badges', style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppButton(label: 'Primary Action', onPressed: () {}),
                AppButton(label: 'Secondary', variant: AppButtonVariant.secondary, onPressed: () {}),
                AppButton(label: 'Outlined', variant: AppButtonVariant.outlined, onPressed: () {}),
                const AppBadge(label: 'ACTIVE', variant: AppBadgeVariant.success),
                const AppBadge(label: 'PENDING', variant: AppBadgeVariant.warning),
                const AppBadge(label: 'DANGER', variant: AppBadgeVariant.danger),
              ],
            ),
            const SizedBox(height: 24),

            // 4. Input Fields & Search
            Text('Inputs & Search', style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary)),
            const SizedBox(height: 12),
            const AppTextField(
              label: 'Search Query',
              hintText: 'Search audit records or occupants...',
              prefixIcon: Icons.search_rounded,
            ),
            const SizedBox(height: 12),
            AppSearchBar(
              hintText: 'Filter payment logs...',
              onChanged: (_) {},
              onFilterTap: () {},
            ),
            const SizedBox(height: 24),

            // 5. Data Table Platform Preview
            Text('Enterprise Data Table Platform', style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary)),
            const SizedBox(height: 12),
            AppDataTable<Map<String, String>>(
              columns: const [
                DataTableColumn(title: 'Feature', cellBuilder: _cellBuilderFeature),
                DataTableColumn(title: 'Category', cellBuilder: _cellBuilderCategory),
                DataTableColumn(title: 'Status', cellBuilder: _cellBuilderStatus),
              ],
              items: const [
                {'feature': 'Resident Directory', 'category': 'Guest', 'status': 'ACTIVE'},
                {'feature': 'Security Deposit', 'category': 'Guest', 'status': 'REFUNDED'},
                {'feature': 'Payment Logs', 'category': 'Financial', 'status': 'PAID'},
                {'feature': 'Misc Expenses', 'category': 'Financial', 'status': 'RECORDED'},
              ],
              mobileCardBuilder: (item) => AppCard(
                child: Text('${item['feature']} - ${item['status']}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _cellBuilderFeature(Map<String, String> item) => Text(item['feature'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold));
  static Widget _cellBuilderCategory(Map<String, String> item) => Text(item['category'] ?? '');
  static Widget _cellBuilderStatus(Map<String, String> item) => AppBadge(label: item['status'] ?? '', variant: AppBadgeVariant.success);

  Widget _buildColorSwatch(String label, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }
}
