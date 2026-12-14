import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/operations_notifier.dart';

/// Persistent High-Priority Notification Center (PDF §10).
/// Supports Tier 1 Critical (unmutable), Tier 2 High, Tier 3 Standard,
/// unread badges, deep-linking, and owner broadcasts.
class PriorityNotificationsPage extends ConsumerStatefulWidget {
  const PriorityNotificationsPage({super.key});

  @override
  ConsumerState<PriorityNotificationsPage> createState() =>
      _PriorityNotificationsPageState();
}

class _PriorityNotificationsPageState
    extends ConsumerState<PriorityNotificationsPage> {
  int? _tierFilter; // null = All, 1 = Critical, 2 = High, 3 = Standard

  void _openBroadcastDialog(int propertyId) {
    final perms = ref.read(permissionsProvider).valueOrNull;
    final canBroadcast =
        perms != null &&
        (perms.isOwner ||
            perms.hasMenuPermission(
              'booking',
              action: PermissionActionType.edit,
            ));
    if (!canBroadcast) return;

    showCupertinoDialog<void>(
      context: context,
      builder: (_) => _PriorityBroadcastDialog(
        onDispatch: (tier, title, body) => ref
            .read(operationsNotifierProvider.notifier)
            .sendBroadcast(
              propertyId: propertyId,
              tier: tier,
              title: title,
              body: body,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opsState = ref.watch(operationsNotifierProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final surfaceColor =
        isDark ? AppTheme.cardDarkBackground : AppTheme.cardLightBackground;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    final dividerColor =
        isDark ? AppTheme.hairlineDividerDark : AppTheme.hairlineDividerLight;

    final filtered = opsState.alerts
        .where((a) => _tierFilter == null || a.tier == _tierFilter)
        .toList();

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryColor,
          onRefresh: () async {
            if (activePropertyId > 0) {
              await ref
                  .read(operationsNotifierProvider.notifier)
                  .loadForProperty(activePropertyId);
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (context.safeCanPop())
                          IconButton(
                            onPressed: () =>
                                context.safePop(fallbackRoute: '/dashboard'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                            icon: Icon(
                              CupertinoIcons.chevron_back,
                              color: textPrimary,
                              size: 22,
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Priority Alerts',
                                style: AppPageLayout.pageTitle(context),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${opsState.unreadAlertsCount} unread · Tier 1 alerts cannot be muted',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PermissionGate(
                          menuKey: 'booking',
                          action: PermissionActionType.edit,
                          hideWhenLocked: true,
                          child: CupertinoButton(
                            key: const Key('notifications_broadcast_button'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                            onPressed: () =>
                                _openBroadcastDialog(activePropertyId),
                            child: const Text(
                              'Broadcast',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tier filter row
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _TierChip(
                          label: 'All',
                          selected: _tierFilter == null,
                          onTap: () => setState(() => _tierFilter = null),
                          dividerColor: dividerColor,
                          textSecondary: textSecondary,
                        ),
                        _TierChip(
                          label: 'Tier 1 · Critical',
                          selected: _tierFilter == 1,
                          onTap: () => setState(() => _tierFilter = 1),
                          dividerColor: dividerColor,
                          textSecondary: textSecondary,
                        ),
                        _TierChip(
                          label: 'Tier 2 · High',
                          selected: _tierFilter == 2,
                          onTap: () => setState(() => _tierFilter = 2),
                          dividerColor: dividerColor,
                          textSecondary: textSecondary,
                        ),
                        _TierChip(
                          label: 'Tier 3 · Standard',
                          selected: _tierFilter == 3,
                          onTap: () => setState(() => _tierFilter = 3),
                          dividerColor: dividerColor,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (opsState.unreadAlertsCount > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => ref
                              .read(operationsNotifierProvider.notifier)
                              .markAllAlertsRead(activePropertyId),
                          child: const Text('Mark all as read'),
                        ),
                      ),

                    if (filtered.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              CupertinoIcons.bell_slash,
                              size: 28,
                              color: textSecondary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No alerts in this tier',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Booking confirmations, DigiLocker results, payment receipts, and rent reminders appear here with instant deep-links.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filtered.map((alert) {
                        return GestureDetector(
                          onTap: () {
                            ref
                                .read(operationsNotifierProvider.notifier)
                                .markAlertRead(alert.notificationId);
                            if (alert.routeTarget != null &&
                                alert.routeTarget!.startsWith('/')) {
                              context.push(alert.routeTarget!);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: alert.isCritical && !alert.isRead
                                    ? AppTheme.primaryColor
                                    : dividerColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      alert.tierLabel,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: alert.isCritical
                                            ? AppTheme.primaryColor
                                            : textSecondary,
                                      ),
                                    ),
                                    if (!alert.isRead)
                                      const Text(
                                        'NEW',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  alert.title,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  alert.body,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color dividerColor;
  final Color textSecondary;

  const _TierChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.dividerColor,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : textSecondary,
          ),
        ),
      ),
    );
  }
}

class _PriorityBroadcastDialog extends StatefulWidget {
  final Future<void> Function(int tier, String title, String body) onDispatch;

  const _PriorityBroadcastDialog({required this.onDispatch});

  @override
  State<_PriorityBroadcastDialog> createState() =>
      _PriorityBroadcastDialogState();
}

class _PriorityBroadcastDialogState extends State<_PriorityBroadcastDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();
  int _selectedTier = 1;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send Priority Alert'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _selectedTier,
            items: const [
              DropdownMenuItem(
                value: 1,
                child: Text('Tier 1 · Critical (Unmutable)'),
              ),
              DropdownMenuItem(value: 2, child: Text('Tier 2 · High')),
              DropdownMenuItem(value: 3, child: Text('Tier 3 · Standard')),
            ],
            onChanged: (v) => setState(() => _selectedTier = v ?? 1),
            decoration: const InputDecoration(labelText: 'Priority Tier'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Message'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_titleCtrl.text.trim().isEmpty ||
                _bodyCtrl.text.trim().isEmpty) {
              return;
            }
            await widget.onDispatch(
              _selectedTier,
              _titleCtrl.text.trim(),
              _bodyCtrl.text.trim(),
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Dispatch'),
        ),
      ],
    );
  }
}
