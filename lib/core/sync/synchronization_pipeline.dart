import 'dart:async';
import 'package:flutter/foundation.dart';

typedef SyncTask = Future<bool> Function();

class SynchronizationPipeline {
  bool _isSyncing = false;

  bool get isSyncing => _isSyncing;

  Future<bool> executePipeline({
    required SyncTask refreshTokensTask,
    required SyncTask refreshProfileTask,
    required SyncTask refreshPropertyTask,
    required SyncTask refreshRolesAndPermissionsTask,
    required SyncTask refreshFeatureFlagsTask,
    required SyncTask refreshDashboardTask,
    required SyncTask replayOfflineQueueTask,
  }) async {
    if (_isSyncing) return false;
    _isSyncing = true;

    try {
      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 1: Refreshing Tokens & Rotation');
      }
      await refreshTokensTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 2: Refreshing User Profile & Organization');
      }
      await refreshProfileTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 3: Refreshing Property Context');
      }
      await refreshPropertyTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 4: Refreshing Roles & Permissions');
      }
      await refreshRolesAndPermissionsTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 5: Refreshing Feature Flags');
      }
      await refreshFeatureFlagsTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 6: Refreshing Dashboard Summary');
      }
      await refreshDashboardTask();

      if (kDebugMode) {
        debugPrint('🔄 [SYNC PIPELINE] Step 7: Replaying Prioritized Offline Queue');
      }
      await replayOfflineQueueTask();

      if (kDebugMode) {
        debugPrint('✅ [SYNC PIPELINE] Synchronization Pipeline Completed Successfully');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ [SYNC PIPELINE] Error during background synchronization: $e');
      }
      return false;
    } finally {
      _isSyncing = false;
    }
  }
}
