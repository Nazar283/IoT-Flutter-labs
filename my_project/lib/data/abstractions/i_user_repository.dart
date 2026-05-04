import 'package:my_project/domain/models/user_model.dart';

abstract class IUserRepository {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUserByEmail(String email);
  Future<void> updateUser(UserModel user);
  Future<void> deleteUser(String email);
}
