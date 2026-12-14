import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Automatically attaches a UUID v4 `Idempotency-Key` header to all high-value
/// financial, booking, and operational mutations listed in the backend contract.
/// Preserves the exact same key on retry attempts to prevent duplicate charges
/// or double-bookings.
class IdempotencyInterceptor extends Interceptor {
  static const String headerName = 'Idempotency-Key';
  static const Uuid _uuid = Uuid();

  static const Set<String> _coveredEndpoints = {
    // Booking mutations
    '/api/booking/insertbooking',
    '/api/booking/updatebooking',
    '/api/booking/deletebooking',
    '/api/booking/addbookingpayment',
    '/api/booking/bookingcheckin',
    '/api/booking/checkoutbooking',
    '/api/booking/bookingextensionconfirm',
    '/api/booking/boookingextensionconfirm',
    '/api/booking/confirmbooking',
    '/api/booking/cancelbooking',
    '/api/booking/bookingemergencycheckout',
    '/api/booking/updatebookingdetailsbysessionid',

    // Payment mutations
    '/api/payment/addpayment',
    '/api/payment/updatepayment',
    '/api/payment/reversepayment',
    '/api/payment/verifyonlinepayment',

    // Staff operational & payroll mutations
    '/api/staff/insertstaffattendance',
    '/api/staff/addstaffsalary',
    '/api/staff/assigncleaningtask',
    '/api/staff/completecleaningtask',
    '/api/staff/cancelcleaningtask',
  };

  static bool requiresIdempotencyKey(String method, String path) {
    final normalizedMethod = method.toUpperCase();
    if (normalizedMethod != 'POST' && normalizedMethod != 'PUT') {
      return false;
    }
    final normalizedPath = path.toLowerCase().split('?').first;
    return _coveredEndpoints.any((route) => normalizedPath.endsWith(route));
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (requiresIdempotencyKey(options.method, options.path)) {
      final existingHeader =
          options.headers[headerName] ??
          options.headers[headerName.toLowerCase()];

      if (existingHeader == null || existingHeader.toString().trim().isEmpty) {
        final persistedKey = options.extra[headerName] as String?;
        final key = (persistedKey != null && persistedKey.isNotEmpty)
            ? persistedKey
            : _uuid.v4();
        options.headers[headerName] = key;
        options.extra[headerName] = key;
      } else {
        options.extra[headerName] = existingHeader.toString();
      }
    }
    handler.next(options);
  }
}
