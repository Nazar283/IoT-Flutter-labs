import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_text_field.dart';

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
    if (nameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmError != null) {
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
    if (!mounted) return;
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
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            width: width > 500 ? 420 : double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create account',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                AppTextField(
                  hint: 'Full name',
                  controller: _nameController,
                  errorText: _nameError,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Email',
                  controller: _emailController,
                  errorText: _emailError,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Password',
                  obscure: true,
                  controller: _passwordController,
                  errorText: _passwordError,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Confirm password',
                  obscure: true,
                  controller: _confirmPasswordController,
                  errorText: _confirmPasswordError,
                ),
                if (_generalError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _generalError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  AppButton(text: 'Register', onPressed: _handleRegister),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
