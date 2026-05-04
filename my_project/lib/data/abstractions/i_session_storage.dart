abstract class ISessionStorage {
  Future<void> saveSession(String email);
  Future<String?> getSession();
  Future<void> clearSession();
}
