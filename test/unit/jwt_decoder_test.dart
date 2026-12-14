import 'package:admin_app/core/security/jwt_decoder_util.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JwtDecoderUtil Unit Tests', () {
    test('isExpired returns true for null or malformed token', () {
      expect(JwtDecoderUtil.isExpired('invalid_token'), isTrue);
    });

    test('isExpiringSoon returns true for token expiring within 5 minutes', () {
      // Create token with exp = 100 seconds from now
      final expUnix = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 100;
      final payload = '{"sub":"user123","exp":$expUnix}';
      final base64Payload = Uri.encodeComponent(payload);
      final dummyToken = 'header.$base64Payload.signature';

      expect(JwtDecoderUtil.isExpiringSoon(dummyToken), isTrue);
    });
  });
}
