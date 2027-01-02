import 'package:shared_preferences/shared_preferences.dart';

/// Where the client keeps what it must remember.
abstract class Store {
  String? read(String key);
  Future<void> write(String key, String value);
}

class MemoryStore implements Store {
  MemoryStore([Map<String, String>? values]) : _values = {...?values};

  final Map<String, String> _values;

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

/// The browser's or the phone's own storage.
class DeviceStore implements Store {
  DeviceStore._(this._preferences);

  static Future<DeviceStore> open() async =>
      DeviceStore._(await SharedPreferences.getInstance());

  final SharedPreferences _preferences;

  @override
  String? read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);
}
