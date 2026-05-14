import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/cubits/auth/auth_cubit.dart';
import 'package:my_project/cubits/auth/auth_state.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/widgets/register_form.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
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
    });
    if ([
      nameError,
      emailError,
      passwordError,
      confirmError,
    ].any((e) => e != null)) {
      return;
    }
    context.read<AuthCubit>().register(
      UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (prev, curr) =>
          prev is AuthLoading && curr is AuthAuthenticated,
      listener: (ctx, _) => Navigator.pushReplacementNamed(ctx, AppRoutes.home),
      builder: (ctx, state) => Scaffold(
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
          generalError: state is AuthFailure ? state.message : null,
          isLoading: state is AuthLoading,
          onRegister: _handleRegister,
        ),
      ),
    );
  }
}
