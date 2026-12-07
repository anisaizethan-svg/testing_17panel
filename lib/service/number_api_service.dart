import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/number.dart';

class NumberApiException implements Exception {
  const NumberApiException(this.message);

  final String message;
}

class NumberApiService {
  const NumberApiService({this.client});

  final http.Client? client;

  Future<Number> getNumberInfo(String value) async {
    final number = double.tryParse(value);
    if (number == null || !number.isFinite) {
      throw const NumberApiException('Enter a valid number');
    }
    final uri = Uri.https('api.mathjs.org', '/v4/', {
      'expr':
          'format(fraction("${_decimalString(number)}"), {fraction: "ratio"})',
    });
    final requestClient = client ?? http.Client();
    try {
      final response = await requestClient
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw NumberApiException('Server error (${response.statusCode})');
      }
      final fraction = jsonDecode(response.body);
      if (fraction is! String ||
          !RegExp(r'^-?\d+(/\d+)?$').hasMatch(fraction)) {
        throw const NumberApiException('Invalid response from the server');
      }
      return Number(value: value, text: '$value as a fraction: $fraction');
    } on FormatException {
      throw const NumberApiException('Invalid response from the server');
    } on TimeoutException {
      throw const NumberApiException('Request timed out');
    } on http.ClientException {
      throw const NumberApiException('No internet connection');
    } finally {
      if (client == null) requestClient.close();
    }
  }

  // The API accepts decimal strings as fractions, including large denominators.
  String _decimalString(double value) {
    final parts = value.abs().toString().split('e');
    if (parts.length == 1) return value.toString();
    final mantissa = parts.first;
    final point = mantissa.indexOf('.');
    final digits = mantissa.replaceAll('.', '');
    final position =
        (point < 0 ? mantissa.length : point) + int.parse(parts.last);
    final sign = value.isNegative ? '-' : '';
    if (position <= 0) return '${sign}0.${'0' * -position}$digits';
    if (position >= digits.length) return sign + digits.padRight(position, '0');
    return '$sign${digits.substring(0, position)}.${digits.substring(position)}';
  }
}
