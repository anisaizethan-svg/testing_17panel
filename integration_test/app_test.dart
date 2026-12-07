import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:testing_17/main.dart';
import 'package:testing_17/service/number_api_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adds 20 and 58.2 and displays number information', (
    tester,
  ) async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['expr'], contains('fraction("78.2")'));
      return http.Response('"391/5"', 200);
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      CalculatorApp(numberApiService: NumberApiService(client: client)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('textField_top_Adding')),
      '20',
    );
    await tester.enterText(
      find.byKey(const ValueKey('textField_bottom_Adding')),
      '58.2',
    );
    await tester.pumpAndSettle();
    expect(find.text('Result: 78.2'), findsOneWidget);

    final button = find.byKey(const ValueKey('elevated_button_Adding'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('78.2 as a fraction: 391/5'), findsOneWidget);
  });
}
