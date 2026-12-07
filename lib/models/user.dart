class User {
  const User({this.id = _defaultId, this.name = _defaultName});

  static const _defaultId = 0;
  static const _defaultName = 'No name';

  final int id;
  final String name;
}
