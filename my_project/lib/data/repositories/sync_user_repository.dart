import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';

class SyncUserRepository implements IUserRepository {
  SyncUserRepository({required this.remote, required this.local});

  final IUserRepository remote;
  final IUserRepository local;

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await remote.saveUser(user);
    } catch (_) {}
    await local.saveUser(user);
  }

  @override
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final remoteUser = await remote.getUserByEmail(email);
      if (remoteUser != null) {
        await local.saveUser(remoteUser);
        return remoteUser;
      }
    } catch (_) {}
    return local.getUserByEmail(email);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await remote.updateUser(user);
    } catch (_) {}
    await local.updateUser(user);
  }

  @override
  Future<void> deleteUser(String email) async {
    try {
      await remote.deleteUser(email);
    } catch (_) {}
    await local.deleteUser(email);
  }
}
