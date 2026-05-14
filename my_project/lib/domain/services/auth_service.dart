import 'package:firebase_auth/firebase_auth.dart';

import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';

class AuthService {
  AuthService(this._localRepo);

  final IUserRepository _localRepo;
  UserModel? _currentUser;
  String? _accessToken;

  UserModel? get currentUser => _currentUser;
  String? get accessToken => _accessToken;

  Future<String?> register(UserModel user) async {
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: user.email,
        password: user.password,
      );
      await cred.user?.updateDisplayName(user.fullName);
      _currentUser = UserModel(
        id: cred.user!.uid,
        fullName: user.fullName,
        email: user.email,
        password: '',
      );
      await _localRepo.saveUser(_currentUser!);
      _accessToken = await cred.user?.getIdToken();
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapError(e.code);
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _currentUser =
          await _localRepo.getUserByEmail(email) ??
          UserModel(
            id: cred.user!.uid,
            fullName: cred.user?.displayName ?? '',
            email: email,
            password: '',
          );
      await _localRepo.saveUser(_currentUser!);
      _accessToken = await cred.user?.getIdToken();
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapError(e.code);
    }
  }

  Future<bool> tryAutoLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    _currentUser =
        await _localRepo.getUserByEmail(user.email ?? '') ??
        UserModel(
          id: user.uid,
          fullName: user.displayName ?? '',
          email: user.email ?? '',
          password: '',
        );
    _accessToken = await user.getIdToken();
    return true;
  }

  Future<void> updateCurrentUser(UserModel updatedUser) async {
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser != null) {
      await fbUser.updateDisplayName(updatedUser.fullName);
    }
    final oldEmail = _currentUser?.email;
    if (oldEmail != null && oldEmail != updatedUser.email) {
      await _localRepo.deleteUser(oldEmail);
    }
    await _localRepo.saveUser(updatedUser);
    _currentUser = updatedUser;
  }

  Future<void> deleteCurrentUser() async {
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser == null) return;
    final email = _currentUser?.email;
    await fbUser.delete();
    if (email != null) {
      await _localRepo.deleteUser(email);
    }
    _currentUser = null;
    _accessToken = null;
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    _currentUser = null;
    _accessToken = null;
  }

  String _mapError(String code) => switch (code) {
    'email-already-in-use' => 'Email already registered',
    'invalid-email' => 'Invalid email address',
    'weak-password' => 'Password is too weak (min 6 chars)',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Invalid credentials',
    'too-many-requests' => 'Too many attempts, try later',
    _ => 'Authentication failed',
  };
}
