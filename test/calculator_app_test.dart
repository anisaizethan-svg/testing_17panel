import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:testing_17/main.dart';
import 'package:testing_17/models/number.dart';
import 'package:testing_17/operation.dart';
import 'package:testing_17/service/number_api_service.dart';

class MockNumberApiService extends Mock implements NumberApiService {}

final _button = find.byKey(const ValueKey('elevated_button_Adding'));

Future<void> _enter(
  WidgetTester tester,
  String operation,
  String first,
  String second,
) async {
  final top = find.byKey(ValueKey('textField_top_$operation'));
  final bottom = find.byKey(ValueKey('textField_bottom_$operation'));
  await tester.ensureVisible(top);
  await tester.enterText(top, first);
  await tester.ensureVisible(bottom);
  await tester.enterText(bottom, second);
  await tester.pump();
}

void main() {
  testWidgets('shows Calculator, four operations and eight decimal fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    expect(find.text('Calculator'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(8));
    for (final operation in Operation.values) {
      final label = operation.label;
      expect(find.text(label), findsOneWidget);
      expect(find.text(operation.symbol), findsOneWidget);
      final field = tester.widget<TextField>(
        find.byKey(ValueKey('textField_top_$label')),
      );
      expect(
        field.keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
      expect(field.decoration?.hintText, 'Enter 1st number');
      expect(find.byKey(ValueKey('textField_bottom_$label')), findsOneWidget);
      expect(find.byKey(ValueKey('elevated_button_$label')), findsOneWidget);
    }
    expect(find.text('Get Number Info'), findsNWidgets(4));
    expect(tester.widget<ElevatedButton>(_button).onPressed, isNull);
  });

  testWidgets('updates results for all operations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    for (final (label, first, second, result) in [
      ('Adding', '20', '58.2', '78.2'),
      ('Subtracting', '12', '3', '9'),
      ('Multiplying', '-2', '3', '-6'),
      ('Dividing', '5', '2', '2.5'),
    ]) {
      await _enter(tester, label, first, second);
      expect(find.text('Result: $result'), findsOneWidget);
    }
  });

  testWidgets('shows loading and then the number information', (
    WidgetTester tester,
  ) async {
    final service = MockNumberApiService();
    final response = Completer<Number>();
    when(() => service.getNumberInfo('78.2'))
        .thenAnswer((_) => response.future);
    await tester.pumpWidget(CalculatorApp(numberApiService: service));
    await _enter(tester, 'Adding', '20', '58.2');
    expect(find.text('Result: 78.2'), findsOneWidget);
    await tester.ensureVisible(_button);
    await tester.pumpAndSettle();
    await tester.tap(_button);
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.widget<ElevatedButton>(_button).onPressed, isNull);

    response.complete(
      const Number(value: '78.2', text: '78.2 as a fraction: 391/5'),
    );
    await tester.pumpAndSettle();
    expect(find.text('78.2 as a fraction: 391/5'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    verify(() => service.getNumberInfo('78.2')).called(1);
  });

  testWidgets('shows invalid input and division by zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await _enter(tester, 'Adding', 'invalid', '20');
    expect(find.text('Enter a valid number'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(_button).onPressed, isNull);
    await _enter(tester, 'Dividing', '5', '0');
    expect(find.text('Cannot divide by zero'), findsOneWidget);
  });

  for (final message in ['Server error (503)', 'No internet connection']) {
    testWidgets('shows $message when the API fails', (
      WidgetTester tester,
    ) async {
      final service = MockNumberApiService();
      when(() => service.getNumberInfo('3'))
          .thenAnswer((_) async => throw NumberApiException(message));
      await tester.pumpWidget(CalculatorApp(numberApiService: service));
      await _enter(tester, 'Adding', '1', '2');
      await tester.ensureVisible(_button);
      await tester.pumpAndSettle();
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text('Result: 3'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(_button).onPressed, isNotNull);
    });
  }

  testWidgets('discards a pending response after an operand changes', (
    WidgetTester tester,
  ) async {
    final service = MockNumberApiService();
    final response = Completer<Number>();
    when(() => service.getNumberInfo('3')).thenAnswer((_) => response.future);
    await tester.pumpWidget(CalculatorApp(numberApiService: service));
    await _enter(tester, 'Adding', '1', '2');
    await tester.ensureVisible(_button);
    await tester.pumpAndSettle();
    await tester.tap(_button);
    await tester.pump();
    await _enter(tester, 'Adding', '2', '2');
    response.complete(const Number(value: '3', text: 'Outdated result'));
    await tester.pumpAndSettle();
    expect(find.text('Result: 4'), findsOneWidget);
    expect(find.text('Outdated result'), findsNothing);
  });
}
