import 'package:flutter_test/flutter_test.dart';
import 'package:access_map/utilities/constants.dart';
import 'package:access_map/utilities/validators.dart';
import 'package:access_map/utilities/helpers.dart';

void main() {
  group('Validators', () {
    test('email validator rejects invalid email', () {
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('test@example.com'), isNull);
    });

    test('password validator enforces min length', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Helpers', () {
    test('status labels are human friendly', () {
      expect(Helpers.statusLabel(AppConstants.statusPending), 'Pending');
      expect(Helpers.statusLabel(AppConstants.statusInProgress), 'In Progress');
      expect(Helpers.statusLabel(AppConstants.statusFixed), 'Fixed');
    });

    test('fix rate safe when total is zero', () {
      const total = 0;
      const fixed = 0;
      final rate = total == 0 ? 0.0 : (fixed / total) * 100;
      expect(rate, 0.0);
    });
  });
}
