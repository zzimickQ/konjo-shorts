import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the user's app-language preference.
class LocaleStorage {
  static const String _key = 'app_locale';

  final FlutterSecureStorage _storage;

  LocaleStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String languageCode) =>
      _storage.write(key: _key, value: languageCode);
}
