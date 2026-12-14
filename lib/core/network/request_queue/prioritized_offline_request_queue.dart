import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum QueuePriority {
  critical,
  high,
  medium,
  low,
}

enum ConflictResolutionStrategy {
  serverWins,
  clientWins,
  merge,
  askUser,
}

/// Thrown when an unsafe mutation (such as bed assignment, booking, check-in,
/// or check-out) is attempted to be queued offline.
class UnsupportedOfflineActionException implements Exception {
  final String endpoint;
  final String message;

  const UnsupportedOfflineActionException(
    this.endpoint, [
    this.message =
        'This action requires a live internet connection to prevent double-bookings or inventory conflicts.',
  ]);

  @override
  String toString() => 'UnsupportedOfflineActionException($endpoint): $message';
}

/// Strict allowlist policy for offline-safe mutations.
/// Only Staff Attendance, Cleaning Tasks, and Expense Logs may be queued offline.
/// Bed assignments, bookings, check-ins, check-outs, and online payment verification
/// MUST require live connectivity.
abstract final class OfflineQueuePolicy {
  static const Set<String> _allowlistedSuffixes = {
    // Staff Attendance
    '/api/staff/insertstaffattendance',
    // Cleaning Tasks
    '/api/staff/assigncleaningtask',
    '/api/staff/completecleaningtask',
    '/api/staff/cancelcleaningtask',
    // Expense Logs (miscellaneous operational expenses)
    '/api/payment/addexpense',
    '/api/expense/add',
    '/api/expenses',
  };

  static const Set<String> _explicitlyBlockedKeywords = {
    '/api/booking/',
    '/api/bed/',
    'checkin',
    'checkout',
    'assignbed',
    'verifyonlinepayment',
    'reversepayment',
  };

  static bool isEndpointAllowedOffline(String endpoint) {
    final normalized = endpoint.trim().toLowerCase().split('?').first;
    if (normalized.isEmpty) return false;

    for (final blocked in _explicitlyBlockedKeywords) {
      if (normalized.contains(blocked)) {
        return false;
      }
    }

    return _allowlistedSuffixes.any(
      (allowed) => normalized == allowed || normalized.endsWith(allowed),
    );
  }
}

class QueuedRequest {
  final String id;
  final String endpoint;
  final String method;
  final Map<String, dynamic> payload;
  final QueuePriority priority;
  final String idempotencyKey;
  final DateTime createdAt;
  int retryCount;

  QueuedRequest({
    required this.id,
    required this.endpoint,
    required this.method,
    required this.payload,
    required this.priority,
    required this.idempotencyKey,
    required this.createdAt,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'endpoint': endpoint,
    'method': method,
    'payload': payload,
    'priority': priority.index,
    'idempotencyKey': idempotencyKey,
    'createdAt': createdAt.toIso8601String(),
    'retryCount': retryCount,
  };

  factory QueuedRequest.fromJson(Map<String, dynamic> json) => QueuedRequest(
    id: json['id'] as String,
    endpoint: json['endpoint'] as String,
    method: json['method'] as String,
    payload: Map<String, dynamic>.from(json['payload'] as Map),
    priority: QueuePriority.values[json['priority'] as int? ?? 2],
    idempotencyKey: json['idempotencyKey'] as String? ?? json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    retryCount: json['retryCount'] as int? ?? 0,
  );
}

abstract class IPrioritizedOfflineRequestQueue {
  Future<void> enqueue(QueuedRequest request);
  Future<List<QueuedRequest>> getQueuedRequests();
  Future<void> removeRequest(String id);
  Future<void> clearQueue();
  Future<void> replayQueue(Future<bool> Function(QueuedRequest request) executor);
}

class PrioritizedOfflineRequestQueue
    implements IPrioritizedOfflineRequestQueue {
  final FlutterSecureStorage _storage;
  static const String _keyQueue = 'auth_prioritized_offline_request_queue';
  bool _isReplaying = false;

  PrioritizedOfflineRequestQueue([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<void> enqueue(QueuedRequest request) async {
    if (!OfflineQueuePolicy.isEndpointAllowedOffline(request.endpoint)) {
      throw UnsupportedOfflineActionException(request.endpoint);
    }

    final list = await getQueuedRequests();

    // Idempotency check: prevent duplicate enqueue of same idempotency key
    if (list.any((item) => item.idempotencyKey == request.idempotencyKey)) {
      return;
    }

    list.add(request);
    await _saveQueue(list);
  }

  @override
  Future<List<QueuedRequest>> getQueuedRequests() async {
    try {
      final jsonStr = await _storage.read(key: _keyQueue);
      if (jsonStr == null || jsonStr.isEmpty) return [];

      final List<dynamic> decoded = json.decode(jsonStr);
      final items = decoded
          .map((item) => QueuedRequest.fromJson(Map<String, dynamic>.from(item)))
          .where((item) => OfflineQueuePolicy.isEndpointAllowedOffline(item.endpoint))
          .toList();

      // Sort strictly by Priority (critical first), then by CreatedAt
      items.sort((a, b) {
        final prioDiff = a.priority.index.compareTo(b.priority.index);
        if (prioDiff != 0) return prioDiff;
        return a.createdAt.compareTo(b.createdAt);
      });

      return items;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> removeRequest(String id) async {
    final list = await getQueuedRequests();
    list.removeWhere((item) => item.id == id);
    await _saveQueue(list);
  }

  @override
  Future<void> clearQueue() async {
    await _storage.delete(key: _keyQueue);
  }

  @override
  Future<void> replayQueue(
    Future<bool> Function(QueuedRequest request) executor,
  ) async {
    if (_isReplaying) return;
    _isReplaying = true;

    try {
      final list = await getQueuedRequests();
      final remaining = List<QueuedRequest>.from(list);
      for (final req in list) {
        req.retryCount++;
        final success = await executor(req);
        if (success || req.retryCount >= 5) {
          remaining.removeWhere((item) => item.id == req.id);
        }
        await _saveQueue(remaining);
      }
    } finally {
      _isReplaying = false;
    }
  }

  Future<void> _saveQueue(List<QueuedRequest> queue) async {
    final encoded = json.encode(queue.map((req) => req.toJson()).toList());
    await _storage.write(key: _keyQueue, value: encoded);
  }
}
