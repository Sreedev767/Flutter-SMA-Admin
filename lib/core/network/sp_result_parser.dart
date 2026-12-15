import 'dart:convert';

/// Shared parser & validator for ASP.NET Core `Dorm-Api` stored-procedure
/// `List<ResultEntity>` (`[{rowNo, result}]`) responses (`BUG-05`, `BUG-09`, `BUG-10`).
///
/// Handles:
/// - Explicit SP errors encoded in HTTP 200 bodies (`ERROR|...`, `ERROR:...`,
///   `FAILED|...`, `FAIL|...`, `success: false`, or non-success `rowNo == 0`
///   mutation replies).
/// - Both lowercase `'result'` and PascalCase `'Result'` keys.
/// - Chunked SQL Server `FOR JSON PATH` responses (>2,033 chars split across
///   multiple `ResultEntity` rows) AND multi-row independent JSON entries.
/// - Plain-text mutation acknowledgements (e.g., `"User Updated Successfully"`)
///   without crashing on `jsonDecode`.
class SpResultParser {
  SpResultParser._();

  static const List<String> _successTokens = <String>[
    'success',
    'added',
    'created',
    'updated',
    'saved',
    'deleted',
    'archived',
    'marked',
    'completed',
    'cancelled',
    'confirmed',
    'checked',
    'upgraded',
    'renewed',
    'assigned',
    'allowed',
    'reversed',
    'sent',
    'recorded',
    'vacated',
  ];

  static const List<String> _defaultWrapperKeys = <String>[
    'items',
    'Items',
    'data',
    'Data',
    'rooms',
    'Rooms',
    'beds',
    'Beds',
    'floors',
    'Floors',
    'images',
    'Images',
    'files',
    'Files',
    'history',
    'History',
    'trends',
    'Trends',
    'alerts',
    'Alerts',
    'records',
    'Records',
    'list',
    'List',
    'rows',
    'Rows',
  ];

  /// Dorm-Api `App_List*` / `App_Get*` read SPs return
  /// `[{rowNo: 0, result: 'ERROR|No <entity> found'}]` when a query simply has
  /// zero matching rows (e.g. a property with configured floors but 0 rooms yet).
  ///
  /// Explicitly excludes fail-closed security/billing sentinels
  /// (`No active subscription found`, `No permissions found`,
  /// `No pending payment found`) and real SQL/validation errors.
  static final RegExp _emptyResultSentinelPattern = RegExp(
    r'^no\s+(?!active\s+subscription\b)(?!permissions\b)(?!pending\s+payment\b)[a-z0-9/\-\s]+?\s+(?:found|pending(?:\s+for\s+[a-z\s]+)?)(?:\s+for\s+[a-z0-9\s\-]+)?\.?$',
    caseSensitive: false,
  );

  /// Returns `true` when [raw] is a Dorm-Api read-SP "no rows found" sentinel
  /// (such as `ERROR|No rooms found` or `ERROR|No floors found`) rather than an
  /// actual server, SQL, permission, or validation failure.
  static bool isEmptyResultResponse(dynamic raw) {
    if (raw == null) return false;
    if (raw is String) return _isEmptyResultSentinel(raw);
    if (raw is List) {
      return raw.length == 1 && isEmptyResultResponse(raw.first);
    }
    if (raw is Map && _isResultEnvelopeMap(raw)) {
      final res = raw['result'] ?? raw['Result'];
      return res is String && _isEmptyResultSentinel(res);
    }
    return false;
  }

  static bool _isEmptyResultSentinel(String value) {
    final trimmed = value.trim();
    if (!_isErrorString(trimmed)) return false;
    final cleaned = _cleanPrefix(trimmed);
    return _emptyResultSentinelPattern.hasMatch(cleaned);
  }

  /// Throws a [FormatException] if [raw] encodes an explicit stored-procedure
  /// error (`ERROR|`, `ERROR:`, `FAILED|`, `FAIL|`, or `success: false`).
  ///
  /// Safe to call on read SP responses (does NOT reject empty read rows where
  /// `rowNo == 0` and `result` is empty or `[]`).
  static void assertNoSpError(
    dynamic raw, {
    String fallbackMessage = 'Server returned an error for this request.',
  }) {
    if (raw == null) return;

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return;
      if (_isErrorString(trimmed)) {
        throw FormatException(_cleanError(trimmed, fallbackMessage));
      }
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          assertNoSpError(
            jsonDecode(trimmed),
            fallbackMessage: fallbackMessage,
          );
        } catch (e) {
          if (e is FormatException && !e.message.startsWith('Unexpected')) {
            rethrow;
          }
        }
      }
      return;
    }

    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          _inspectErrorOnlyMap(
            Map<String, dynamic>.from(item),
            fallbackMessage: fallbackMessage,
          );
        } else if (item is String && _isErrorString(item)) {
          throw FormatException(_cleanError(item, fallbackMessage));
        }
      }
      return;
    }

    if (raw is Map) {
      _inspectErrorOnlyMap(
        Map<String, dynamic>.from(raw),
        fallbackMessage: fallbackMessage,
      );
    }
  }

  /// Throws a [FormatException] with a clean user-facing message if [raw]
  /// represents a stored-procedure error response (`ERROR|...`, `rowNo == 0`
  /// with non-success message, or `success == false`).
  static void assertMutationSuccess(
    dynamic raw, {
    String fallbackMessage = 'Operation could not be completed on the server.',
  }) {
    if (raw == null) return;

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return;
      if (_isErrorString(trimmed)) {
        throw FormatException(_cleanError(trimmed, fallbackMessage));
      }
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          assertMutationSuccess(
            jsonDecode(trimmed),
            fallbackMessage: fallbackMessage,
          );
        } catch (e) {
          if (e is FormatException && !e.message.startsWith('Unexpected')) {
            rethrow;
          }
        }
      }
      return;
    }

    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          _inspectResultMap(
            Map<String, dynamic>.from(item),
            fallbackMessage: fallbackMessage,
          );
        } else if (item is String && _isErrorString(item)) {
          throw FormatException(_cleanError(item, fallbackMessage));
        }
      }
      return;
    }

    if (raw is Map) {
      _inspectResultMap(
        Map<String, dynamic>.from(raw),
        fallbackMessage: fallbackMessage,
      );
    }
  }

  /// Unwraps ASP.NET Core `List<ResultEntity>` (`[{rowNo, result: "<json>"}]`),
  /// chunked SQL `FOR JSON` strings (>2,033 chars), multi-row `ResultEntity`
  /// payloads, `{ data: ... }` envelopes, or direct JSON maps/lists.
  ///
  /// When [throwOnError] is `true` (default), explicit SP error rows (`ERROR|...`)
  /// throw a [FormatException] instead of silently returning empty lists or ₹0.
  static dynamic extractData(
    dynamic responseData, {
    bool throwOnError = true,
    bool treatEmptySentinelAsNull = true,
    String errorFallback = 'Server returned an error while loading data.',
  }) {
    if (responseData == null) return null;

    if (treatEmptySentinelAsNull && isEmptyResultResponse(responseData)) {
      return null;
    }

    if (throwOnError) {
      assertNoSpError(responseData, fallbackMessage: errorFallback);
    }

    if (responseData is String) {
      final trimmed = responseData.trim();
      if (trimmed.isEmpty) return null;
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          return extractData(
            jsonDecode(trimmed),
            throwOnError: throwOnError,
            errorFallback: errorFallback,
          );
        } catch (e) {
          if (e is FormatException && !e.message.startsWith('Unexpected')) {
            rethrow;
          }
          return trimmed;
        }
      }
      return trimmed;
    }

    if (responseData is List) {
      if (responseData.isEmpty) return const <dynamic>[];
      final first = responseData.first;
      if (first is Map && _isResultEnvelopeMap(first)) {
        if (responseData.length == 1) {
          return extractData(
            first['result'] ?? first['Result'],
            throwOnError: throwOnError,
            errorFallback: errorFallback,
          );
        }

        // First attempt concatenating string chunks for SQL Server `FOR JSON PATH`
        // responses split across rows at the 2,033-character boundary.
        final stringChunks = <String>[];
        var allStrings = true;
        for (final row in responseData) {
          if (row is Map && _isResultEnvelopeMap(row)) {
            final rawVal = row['result'] ?? row['Result'];
            if (rawVal is String) {
              stringChunks.add(rawVal);
            } else if (rawVal != null) {
              allStrings = false;
              break;
            }
          } else {
            allStrings = false;
            break;
          }
        }

        if (allStrings && stringChunks.isNotEmpty) {
          final joined = stringChunks.join().trim();
          if (joined.startsWith('[') || joined.startsWith('{')) {
            try {
              final decodedJoined = jsonDecode(joined);
              return extractData(
                decodedJoined,
                throwOnError: throwOnError,
                errorFallback: errorFallback,
              );
            } catch (_) {
              // Not a single chunked JSON string; fall through to per-row decode.
            }
          }
        }

        // Multi-row independent ResultEntity items: decode each row cleanly.
        final items = <dynamic>[];
        for (final row in responseData) {
          if (row is Map) {
            final rawVal = _isResultEnvelopeMap(row)
                ? (row['result'] ?? row['Result'])
                : row;
            final decoded = extractData(
              rawVal,
              throwOnError: throwOnError,
              errorFallback: errorFallback,
            );
            if (decoded is List) {
              items.addAll(decoded);
            } else if (decoded != null) {
              items.add(decoded);
            }
          }
        }
        return items;
      }
      return responseData;
    }

    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      if (map.containsKey('result') || map.containsKey('Result')) {
        return extractData(
          map['result'] ?? map['Result'],
          throwOnError: throwOnError,
          errorFallback: errorFallback,
        );
      }
      if (map.containsKey('data') && map['data'] != null) {
        return extractData(
          map['data'],
          throwOnError: throwOnError,
          errorFallback: errorFallback,
        );
      }
      if (map.containsKey('Data') && map['Data'] != null) {
        return extractData(
          map['Data'],
          throwOnError: throwOnError,
          errorFallback: errorFallback,
        );
      }
      return map;
    }

    return responseData;
  }

  /// Single shared extractor returning normalized `List<Map<String, dynamic>>`
  /// for all DormIn data sources (`BUG-09`).
  static List<Map<String, dynamic>> extractMapList(
    dynamic responseData, {
    List<String> wrapperKeys = _defaultWrapperKeys,
    bool throwOnError = true,
    String errorFallback = 'Server returned an error while loading data.',
  }) {
    final extracted = extractData(
      responseData,
      throwOnError: throwOnError,
      errorFallback: errorFallback,
    );
    if (extracted is List) {
      return extracted
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (extracted is Map) {
      final map = Map<String, dynamic>.from(extracted);
      for (final key in wrapperKeys) {
        if (map[key] is List) {
          return (map[key] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      if (map.isNotEmpty) {
        return <Map<String, dynamic>>[map];
      }
    }
    return const <Map<String, dynamic>>[];
  }

  /// Extracts a single JSON object map (or `null` if empty / plain-text status).
  static Map<String, dynamic>? extractSingleMap(
    dynamic responseData, {
    bool throwOnError = true,
    String errorFallback = 'Server returned an error while loading data.',
  }) {
    final list = extractMapList(
      responseData,
      throwOnError: throwOnError,
      errorFallback: errorFallback,
    );
    return list.isNotEmpty ? list.first : null;
  }

  static bool _isResultEnvelopeMap(Map<dynamic, dynamic> map) {
    return map.containsKey('result') || map.containsKey('Result');
  }

  static bool _isErrorString(String value) {
    final upper = value.trim().toUpperCase();
    return upper.startsWith('ERROR|') ||
        upper.startsWith('ERROR:') ||
        upper.startsWith('FAILED|') ||
        upper.startsWith('FAIL|');
  }

  static void _inspectErrorOnlyMap(
    Map<String, dynamic> map, {
    required String fallbackMessage,
  }) {
    final successVal = map['success'] ?? map['Success'];
    if (successVal is bool && !successVal) {
      final msg = _firstNonEmpty(map, const [
        'message',
        'Message',
        'result',
        'Result',
        'error',
        'Error',
        'detail',
      ]);
      throw FormatException(_cleanError(msg, fallbackMessage));
    }

    final rawResult = (map['result'] ?? map['Result'])?.toString().trim() ?? '';
    if (rawResult.isNotEmpty && _isErrorString(rawResult)) {
      throw FormatException(_cleanError(rawResult, fallbackMessage));
    }
  }

  static void _inspectResultMap(
    Map<String, dynamic> map, {
    required String fallbackMessage,
  }) {
    _inspectErrorOnlyMap(map, fallbackMessage: fallbackMessage);

    final hasRowNo = map.containsKey('rowNo') || map.containsKey('RowNo');
    final rowNo = _toInt(map['rowNo'] ?? map['RowNo']);
    final rawResult = (map['result'] ?? map['Result'])?.toString().trim() ?? '';

    if (hasRowNo && rowNo == 0) {
      // Some legacy SPs return `SELECT SCOPE_IDENTITY() AS NewId, 'Added Successfully' AS Result`
      // where Dapper leaves ResultEntity.rowNo at default 0 even on success.
      final lower = rawResult.toLowerCase();
      final looksJson = rawResult.startsWith('{') || rawResult.startsWith('[');
      final looksExplicitSuccess =
          looksJson ||
          _successTokens.any((token) => lower.contains(token));
      if (!looksExplicitSuccess && rawResult.isNotEmpty) {
        throw FormatException(_cleanError(rawResult, fallbackMessage));
      }
    }
  }

  /// Extracts a human-readable status message from a `ResultEntity` response.
  static String? extractMessage(dynamic raw) {
    if (raw is String) {
      final t = raw.trim();
      return t.isEmpty ? null : _cleanPrefix(t);
    }
    if (raw is List && raw.isNotEmpty) {
      return extractMessage(raw.first);
    }
    if (raw is Map) {
      final res =
          raw['result'] ?? raw['Result'] ?? raw['message'] ?? raw['Message'];
      if (res != null) {
        final t = res.toString().trim();
        if (t.isNotEmpty && !t.startsWith('{') && !t.startsWith('[')) {
          return _cleanPrefix(t);
        }
      }
    }
    return null;
  }

  /// Parses trailing IDs such as `Room Created Successfully|RoomId=42` or
  /// `Room Type Created Successfully|RoomTypeId=12`.
  static int? extractTaggedId(dynamic raw, String tagName) {
    final msg = _rawResultString(raw);
    if (msg == null || msg.isEmpty) return null;
    final match = RegExp(
      '$tagName\\s*=\\s*(\\d+)',
      caseSensitive: false,
    ).firstMatch(msg);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  static String? _rawResultString(dynamic raw) {
    if (raw is String) return raw;
    if (raw is List && raw.isNotEmpty) return _rawResultString(raw.first);
    if (raw is Map) {
      return (raw['result'] ?? raw['Result'])?.toString();
    }
    return null;
  }

  static String _cleanError(String? raw, String fallback) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final cleaned = _cleanPrefix(raw.trim());
    return cleaned.isEmpty ? fallback : cleaned;
  }

  static String _cleanPrefix(String value) {
    final upper = value.toUpperCase();
    for (final prefix in const [
      'ERROR|',
      'ERROR:',
      'SUCCESS|',
      'FAILED|',
      'FAIL|',
    ]) {
      if (upper.startsWith(prefix)) {
        return value.substring(prefix.length).trim();
      }
    }
    return value.trim();
  }

  static String? _firstNonEmpty(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }
}
