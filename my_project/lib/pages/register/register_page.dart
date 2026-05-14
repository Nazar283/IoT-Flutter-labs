import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/widgets/register_form.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({required this.authService, super.key});

  final AuthService authService;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _generalError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final nameError = Validators.validateFullName(_nameController.text);
    final emailError = Validators.validateEmail(_emailController.text);
    final passwordError = Validators.validatePassword(_passwordController.text);
    final confirmError = Validators.validateConfirmPassword(
      _confirmPasswordController.text,
      _passwordController.text,
    );
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmPasswordError = confirmError;
      _generalError = null;
    });
    if ([
      nameError,
      emailError,
      passwordError,
      confirmError,
    ].any((e) => e != null)) {
      return;
    }
    setState(() => _isLoading = true);
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
      password: _passwordController.text,
    );
    final error = await widget.authService.register(user);
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = false;
      _generalError = error;
    });
    if (error == null) {
      await Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: RegisterForm(
        nameController: _nameController,
        emailController: _emailController,
        passwordController: _passwordController,
        confirmPasswordController: _confirmPasswordController,
        nameError: _nameError,
        emailError: _emailError,
        passwordError: _passwordError,
        confirmPasswordError: _confirmPasswordError,
        generalError: _generalError,
        isLoading: _isLoading,
        onRegister: _handleRegister,
      ),
    );
  }
}
