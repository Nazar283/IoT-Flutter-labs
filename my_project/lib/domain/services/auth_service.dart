import 'package:my_project/data/abstractions/i_session_storage.dart';
import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';

class AuthService {
  AuthService(this._repository, this._sessionStorage);

  final IUserRepository _repository;
  final ISessionStorage _sessionStorage;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<String?> register(UserModel user) async {
    final existing = await _repository.getUserByEmail(user.email);
    if (existing != null) {
      return 'User with this email already exists';
    }
    await _repository.saveUser(user);
    _currentUser = user;
    await _sessionStorage.saveSession(user.email);
    return null;
  }

  Future<String?> login(String email, String password) async {
    final user = await _repository.getUserByEmail(email);
    if (user == null) return 'User not found';
    if (user.password != password) return 'Invalid password';
    _currentUser = user;
    await _sessionStorage.saveSession(email);
    return null;
  }

  Future<bool> tryAutoLogin() async {
    final email = await _sessionStorage.getSession();
    if (email == null) return false;
    final user = await _repository.getUserByEmail(email);
    if (user == null) {
      await _sessionStorage.clearSession();
      return false;
    }
    _currentUser = user;
    return true;
  }

  Future<void> updateCurrentUser(UserModel updatedUser) async {
    final oldEmail = _currentUser?.email;
    if (oldEmail != null && oldEmail != updatedUser.email) {
      await _repository.deleteUser(oldEmail);
      await _sessionStorage.saveSession(updatedUser.email);
    }
    await _repository.updateUser(updatedUser);
    _currentUser = updatedUser;
  }

  Future<void> deleteCurrentUser() async {
    final email = _currentUser?.email;
    if (email != null) {
      await _repository.deleteUser(email);
      await _sessionStorage.clearSession();
      _currentUser = null;
    }
  }

  Future<void> logout() async {
    await _sessionStorage.clearSession();
    _currentUser = null;
  }
}
