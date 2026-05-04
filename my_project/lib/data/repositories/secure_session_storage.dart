import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:my_project/data/abstractions/i_session_storage.dart';

class SecureSessionStorage implements ISessionStorage {
  const SecureSessionStorage();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _sessionKey = 'session_email';

  @override
  Future<void> saveSession(String email) =>
      _storage.write(key: _sessionKey, value: email);

  @override
  Future<String?> getSession() => _storage.read(key: _sessionKey);

  @override
  Future<void> clearSession() => _storage.delete(key: _sessionKey);
}
