import 'dart:convert';

import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalUserRepository implements IUserRepository {
  static const String _prefix = 'user_';

  @override
  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix${user.email}', jsonEncode(user.toJson()));
  }

  @override
  Future<UserModel?> getUserByEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('$_prefix$email');
    if (data == null) return null;
    return UserModel.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  @override
  Future<void> updateUser(UserModel user) => saveUser(user);

  @override
  Future<void> deleteUser(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$email');
  }
}
