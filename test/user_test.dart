import 'package:flutter_test/flutter_test.dart';
import 'package:testing_17/models/user.dart';

void main() {
  group('User', () {
    test('has an int id', () => expect(const User().id, isA<int>()));
    test('has a String name', () => expect(const User().name, isA<String>()));
    test('defaults to id 0', () => expect(const User().id, 0));
    test('defaults to No name', () => expect(const User().name, 'No name'));
    test('accepts a custom id and name', () {
      const user = User(id: 17, name: 'Ada');
      expect(user.id, 17);
      expect(user.name, 'Ada');
    });
  });
}
