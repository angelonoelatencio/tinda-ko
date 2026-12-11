import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/money/centavos.dart';

void main() {
  group('Centavos.formatPeso', () {
    test('1250 centavos is ₱12.50', () {
      expect(Centavos.formatPeso(1250), '₱12.50');
    });

    test('always shows two decimals', () {
      expect(Centavos.formatPeso(0), '₱0.00');
      expect(Centavos.formatPeso(5), '₱0.05');
      expect(Centavos.formatPeso(900), '₱9.00');
    });

    test('groups thousands', () {
      expect(Centavos.formatPeso(123456789), '₱1,234,567.89');
    });
  });

  group('Centavos.validateSellingPrice', () {
    test('accepts zero and positive values', () {
      expect(Centavos.validateSellingPrice(0), 0);
      expect(Centavos.validateSellingPrice(2300), 2300);
    });

    test('rejects negative selling prices', () {
      expect(() => Centavos.validateSellingPrice(-1), throwsArgumentError);
    });
  });
}
