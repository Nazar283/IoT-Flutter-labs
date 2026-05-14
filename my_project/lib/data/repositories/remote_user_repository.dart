import 'package:my_project/core/network/api_client.dart';
import 'package:my_project/data/abstractions/i_user_repository.dart';
import 'package:my_project/domain/models/user_model.dart';

class RemoteUserRepository implements IUserRepository {
  RemoteUserRepository(this._apiClient, {this.tokenProvider});

  final ApiClient _apiClient;
  final Future<String?> Function()? tokenProvider;

  @override
  Future<void> saveUser(UserModel user) async {
    await _apiClient.postJson('/users/add', {
      'firstName': _firstName(user.fullName),
      'lastName': _lastName(user.fullName),
      'email': user.email,
      'username': _username(user.email),
      'password': user.password,
    }, token: await _token());
  }

  @override
  Future<UserModel?> getUserByEmail(String email) async {
    final data = await _apiClient.getJson('/users?limit=100');
    final users = data['users'] as List<dynamic>? ?? [];
    Map<String, dynamic>? userJson;
    for (final raw in users) {
      final current = raw as Map<String, dynamic>;
      if ((current['email'] as String? ?? '').toLowerCase() == email) {
        userJson = current;
        break;
      }
    }
    if (userJson == null) return null;
    final fullName =
        '${userJson['firstName'] ?? ''} ${userJson['lastName'] ?? ''}'.trim();
    return UserModel(
      id: '${userJson['id']}',
      fullName: fullName,
      email: (userJson['email'] as String? ?? '').toLowerCase(),
      password: userJson['password'] as String? ?? '',
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _apiClient.putJson('/users/${user.id}', {
      'firstName': _firstName(user.fullName),
      'lastName': _lastName(user.fullName),
      'email': user.email,
      'password': user.password,
    }, token: await _token());
  }

  @override
  Future<void> deleteUser(String email) async {
    final user = await getUserByEmail(email);
    if (user == null) return;
    await _apiClient.delete('/users/${user.id}', token: await _token());
  }

  Future<String?> _token() async =>
      tokenProvider == null ? null : tokenProvider!();

  String _firstName(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty || parts.first.isEmpty) return fullName;
    return parts.first;
  }

  String _lastName(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length < 2) return '';
    return parts.sublist(1).join(' ');
  }

  String _username(String email) => email.split('@').first;
}
