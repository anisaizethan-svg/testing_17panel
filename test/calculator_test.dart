import 'package:flutter_test/flutter_test.dart';
import 'package:testing_17/calculator.dart';
import 'package:testing_17/operation.dart';

void main() {
  const calculator = Calculator();
  group('Calculator', () {
    test('adds numbers', () {
      expect(calculator.calculate(Operation.adding, '20', '58.2'), 78.2);
    });
    test('subtracts numbers', () {
      expect(calculator.calculate(Operation.subtracting, '10', '4'), 6);
    });
    test('multiplies decimal and negative numbers', () {
      expect(calculator.calculate(Operation.multiplying, '-2,5', '4'), -10);
    });
    test('divides numbers with a fractional result', () {
      expect(calculator.calculate(Operation.dividing, '7', '2'), 3.5);
    });
    test('formats common decimal results without floating-point noise', () {
      final result = calculator.calculate(Operation.adding, '0.1', '0.2');
      expect(result, closeTo(0.3, 1e-15));
      expect(Calculator.format(result), '0.3');
    });
    test('rejects division by zero', () {
      expect(
        () => calculator.calculate(Operation.dividing, '7', '-0.0'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'Cannot divide by zero',
          ),
        ),
      );
    });
    test('rejects invalid and nonfinite operands', () {
      for (final invalid in ['', 'abc', 'NaN', 'Infinity', '1,2.3']) {
        expect(
          () => calculator.calculate(Operation.adding, '5', invalid),
          throwsFormatException,
          reason: 'Invalid operand: $invalid',
        );
      }
    });
    test('rejects numeric overflow', () {
      expect(
        () => calculator.calculate(Operation.multiplying, '1e308', '10'),
        throwsFormatException,
      );
    });
  });
}
