import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:testing_17/service/number_api_service.dart';

class MockClient extends Mock implements http.Client {}

void main() {
  setUpAll(() => registerFallbackValue(Uri()));

  late MockClient client;
  late NumberApiService service;

  setUp(() {
    client = MockClient();
    service = NumberApiService(client: client);
  });

  group('NumberApiService', () {
    test('returns number information from a successful response', () async {
      when(() => client.get(any()))
          .thenAnswer((_) async => http.Response('"391/5"', 200));
      final result = await service.getNumberInfo('78.2');
      expect(result.value, '78.2');
      expect(result.text, '78.2 as a fraction: 391/5');
      final uri = verify(() => client.get(captureAny())).captured.single as Uri;
      expect(uri.scheme, 'https');
      expect(uri.host, 'api.mathjs.org');
      expect(uri.path, '/v4/');
      expect(uri.queryParameters['expr'], contains('fraction("78.2")'));
    });

    test('reports a server error', () async {
      when(() => client.get(any()))
          .thenAnswer((_) async => http.Response('Unavailable', 503));
      await expectLater(
        service.getNumberInfo('78.2'),
        _throwsApiError('Server error (503)'),
      );
    });

    test('reports a network failure', () async {
      when(() => client.get(any())).thenThrow(http.ClientException('Offline'));
      await expectLater(
        service.getNumberInfo('78.2'),
        _throwsApiError('No internet connection'),
      );
    });

    test('rejects malformed response data', () async {
      when(() => client.get(any()))
          .thenAnswer((_) async => http.Response('<html>', 200));
      await expectLater(
        service.getNumberInfo('78.2'),
        _throwsApiError('Invalid response from the server'),
      );
    });
  });
}

Matcher _throwsApiError(String message) => throwsA(
  isA<NumberApiException>().having(
    (error) => error.message,
    'message',
    message,
  ),
);
