import 'operation.dart';

class Calculator {
  const Calculator();

  double calculate(Operation operation, String first, String second) {
    final a = _parse(first);
    final b = _parse(second);
    if (operation == Operation.dividing && b == 0) {
      throw const FormatException('Cannot divide by zero');
    }
    final result = switch (operation) {
      Operation.adding => a + b,
      Operation.subtracting => a - b,
      Operation.multiplying => a * b,
      Operation.dividing => a / b,
    };
    if (!result.isFinite) {
      throw const FormatException('Result is out of range');
    }
    return result;
  }

  double _parse(String input) {
    final value = double.tryParse(input.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite) {
      throw const FormatException('Enter a valid number');
    }
    return value;
  }

  // Keep common decimal results readable despite binary floating-point noise.
  static String format(double value) {
    if (value == 0) return '0';
    final rounded = double.parse(value.toStringAsPrecision(15));
    final shouldRound =
        value != value.truncateToDouble() &&
        (value - rounded).abs() <= value.abs() * 2.22e-16;
    final text = (shouldRound ? rounded : value).toString();
    return text.replaceFirst(RegExp(r'\.0(?=e|$)'), '');
  }
}
