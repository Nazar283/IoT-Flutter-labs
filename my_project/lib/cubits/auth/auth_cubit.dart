import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/cubits/auth/auth_state.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/domain/services/auth_service.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth) : super(AuthInitial());

  final AuthService _auth;

  UserModel? get currentUser => _auth.currentUser;

  Future<bool> tryAutoLogin() async {
    final loggedIn = await _auth.tryAutoLogin();
    if (loggedIn && _auth.currentUser != null) {
      emit(AuthAuthenticated(_auth.currentUser!));
    } else {
      emit(AuthUnauthenticated());
    }
    return loggedIn;
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    final error = await _auth.login(email, password);
    if (error != null) {
      emit(AuthFailure(error));
    } else {
      emit(AuthAuthenticated(_auth.currentUser!));
    }
  }

  Future<void> register(UserModel user) async {
    emit(AuthLoading());
    final error = await _auth.register(user);
    if (error != null) {
      emit(AuthFailure(error));
    } else {
      emit(AuthAuthenticated(_auth.currentUser!));
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    emit(AuthLoading());
    await _auth.updateCurrentUser(updated);
    if (_auth.currentUser != null) {
      emit(AuthAuthenticated(_auth.currentUser!));
    }
  }

  Future<void> deleteAccount() async {
    emit(AuthLoading());
    await _auth.deleteCurrentUser();
    emit(AuthUnauthenticated());
  }

  Future<void> logout() async {
    await _auth.logout();
    emit(AuthUnauthenticated());
  }
}
