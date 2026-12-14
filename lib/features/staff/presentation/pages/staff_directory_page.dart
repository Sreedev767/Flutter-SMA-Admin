import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../application/providers/staff_providers.dart';
import '../widgets/staff_card.dart';

class StaffDirectoryPage extends ConsumerWidget {
  const StaffDirectoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.semanticColors;
    final state = ref.watch(staffDirectoryNotifierProvider);
    final notifier = ref.read(staffDirectoryNotifierProvider.notifier);

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Staff Directory',
          subtitle:
              'View and manage all registered staff members and their profiles.',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        body: RefreshIndicator(
          onRefresh: () => notifier.loadStaff(),
          color: colors.brandPrimary,
          backgroundColor: colors.surfaceContainer,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Input Bar
                AppSearchBar(
                  hintText: 'Search Staff ...',
                  onChanged: (val) => notifier.setSearchQuery(val),
                ),
                const SizedBox(height: 16),

                // Add Staff Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/staff/new'),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'Add Staff',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Staff Members List
                if (state.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colors.brandPrimary,
                      ),
                    ),
                  )
                else if (state.errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(color: colors.danger),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else if (state.filteredStaffMembers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No staff members found.',
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.filteredStaffMembers.length,
                    itemBuilder: (context, index) {
                      final staff = state.filteredStaffMembers[index];
                      return StaffCard(
                        staff: staff,
                        onTap: () {
                          context.push(
                            '/staff/${staff.staffId}',
                            extra: staff,
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
