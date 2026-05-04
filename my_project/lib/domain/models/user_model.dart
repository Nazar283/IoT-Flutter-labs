class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    password: json['password'] as String,
  );

  final String id;
  final String fullName;
  final String email;
  final String password;

  UserModel copyWith({String? fullName, String? email, String? password}) =>
      UserModel(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        password: password ?? this.password,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'password': password,
  };
}
