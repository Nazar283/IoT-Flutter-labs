import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';

class AuthService {
  AuthService(this._repository);

  final IUserRepository _repository;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<String?> register(UserModel user) async {
    final existing = await _repository.getUserByEmail(user.email);
    if (existing != null) {
      return 'User with this email already exists';
    }
    await _repository.saveUser(user);
    _currentUser = user;
    return null;
  }

  Future<String?> login(String email, String password) async {
    final user = await _repository.getUserByEmail(email);
    if (user == null) return 'User not found';
    if (user.password != password) return 'Invalid password';
    _currentUser = user;
    return null;
  }

  Future<void> updateCurrentUser(UserModel updatedUser) async {
    final oldEmail = _currentUser?.email;
    if (oldEmail != null && oldEmail != updatedUser.email) {
      await _repository.deleteUser(oldEmail);
    }
    await _repository.updateUser(updatedUser);
    _currentUser = updatedUser;
  }

  Future<void> deleteCurrentUser() async {
    final email = _currentUser?.email;
    if (email != null) {
      await _repository.deleteUser(email);
      _currentUser = null;
    }
  }

  void logout() {
    _currentUser = null;
  }
}
