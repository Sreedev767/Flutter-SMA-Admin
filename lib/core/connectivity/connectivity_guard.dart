import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/authentication/application/auth_notifier.dart';
import '../../features/authentication/application/auth_state.dart';
import '../../features/authentication/presentation/widgets/skeletons/production_skeletons.dart';
import 'connectivity_notifier.dart';
import 'connectivity_status.dart';

class ConnectivityGuard extends ConsumerWidget {
  final Widget child;
  final Widget? customSkeleton;

  const ConnectivityGuard({
    super.key,
    required this.child,
    this.customSkeleton,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityStatus = ref.watch(connectivityNotifierProvider);
    final authState = ref.watch(authNotifierProvider);

    final bool isOffline = connectivityStatus == ConnectivityStatus.offline ||
        connectivityStatus == ConnectivityStatus.limitedInternet ||
        authState.status == AuthStatus.waitingForInternet;

    return Stack(
      children: [
        // Preserves child widget tree underneath
        child,

        if (isOffline) ...[
          // Full-screen overlay blocking interaction and rendering skeleton layout
          Positioned.fill(
            child: Material(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(
                child: Column(
                  children: [
                    // Blocking No Internet Top Banner
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      color: Colors.amber.shade900,
                      child: Row(
                        children: const [
                          Icon(Icons.wifi_off_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No Internet Connection — Reconnecting automatically...',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Matching Page Skeleton Layout
                    Expanded(
                      child: customSkeleton ?? const DashboardSkeletonLayout(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
